import json
import os
import sys
import unittest
from datetime import datetime, timezone
from pathlib import Path
from types import SimpleNamespace as NS
from unittest import mock

from botocore.exceptions import ClientError

sys.path.insert(0, str(Path(__file__).parent.parent))
import handler as h  # noqa: E402

ENV = {"PROVIDER": "anthropic", "STACK_NAME": "ngo-prod", "TOPIC_ARN": "arn:topic", "USAGE_TABLE": "usage",
       "DAILY_LIMIT": "10", "API_KEY_PARAMETER": "/key", "ECR_REPOSITORY": "ngo-backend",
       "GITHUB_REPOSITORY": "o/r", "AWS_REGION": "ap-south-1"}


def sns(state="ALARM", **extra):
    message = {"AlarmName": "ngo-prod-backend-errors", "NewStateValue": state, "NewStateReason": "r", **extra}
    return {"Records": [{"Sns": {"Message": json.dumps(message)}}]}


def reply(text="WHAT HAPPENED: x", stop="end_turn"):
    content = [NS(type="thinking", thinking="")] + ([NS(type="text", text=text)] if text else [])
    return NS(model=h.MODEL, stop_reason=stop, content=content, usage=NS(input_tokens=1, output_tokens=1))


class Redaction(unittest.TestCase):
    def test_removes_secrets_and_personal_data(self):
        for text, secret in [
            ("login failed for asha.k@example.co.in", "asha.k@"),
            ("phone 9876543210 saved", "9876543210"),
            ("phone +91 98765 43210 saved", "43210"),
            ("DB_PASSWORD=hunter2!x next", "hunter2"),
            ("password: 'two words' next", "two words"),
            ('{"admin_password_hash": "abc123"}', "abc123"),
            ("jdbc:postgresql://db/ngo?user=u&password=hunter2&ssl=true", "hunter2"),
            ("hash pbkdf2$120000$Sa2I==$iCWV=", "Sa2I"),
            ("Cookie: JSESSIONID=AB12; other=1", "AB12"),
            ("client 203.0.113.9 blocked", "203.0.113.9"),
            ("Detail: Key (txt_name)=(Asha Patil) already exists.", "Asha"),
            ("Detail: Failing row contains (7, Asha Patil, Pune (W), null).", "Asha"),
            ("header x9" + "aB3" * 16, "aB3aB3"),
        ]:
            with self.subTest(text=text):
                self.assertNotIn(secret, h.redact(text))

    def test_keeps_what_a_diagnosis_needs(self):
        for text in [
            "at ngo.UserLogin.doPost(UserLogin.java:57)",
            "org.postgresql.util.PSQLException: ERROR: relation \"register\" does not exist",
            "AWS/RDS FreeStorageSpace (Minimum): 06:05=2.0207e+10 06:10=20207015501",
            "2026-12-19T06:05:06.659Z Task timed out after 30.00 seconds",
            "arn:aws:lambda:ap-south-1:413948095982:function:ngo-prod-backend",
            "24e8135 Add monitoring",
        ]:
            with self.subTest(text=text):
                self.assertEqual(text, h.redact(text))


@mock.patch.dict(os.environ, ENV)
class Handler(unittest.TestCase):
    def setUp(self):
        self.aws = {n: mock.MagicMock(name=n) for n in ("sns", "dynamodb", "ssm", "logs", "cloudwatch", "rds", "ecr")}
        for patcher in (mock.patch.object(h.boto3, "client", side_effect=lambda n, **k: self.aws[n]),
                        mock.patch.object(h, "SOURCES", [("backend_logs", lambda n, t: "SEVERE boom a@b.com")]),
                        mock.patch.object(h.Path, "read_text", return_value="RUNBOOK\n| `ngo-prod-backend-errors` | Crashed | Read the logs. |\n"),
                        mock.patch("builtins.print")):
            patcher.start()
            self.addCleanup(patcher.stop)

    def published(self):
        return self.aws["sns"].publish.call_args.kwargs

    def test_alarm_gives_a_report_that_cannot_trigger_another(self):
        with mock.patch.object(h, "ask_claude", return_value="REPORT") as ask:
            h.handler(sns(), None)
        prompt = ask.call_args.args[0]
        self.assertIn("SEVERE boom [email]", prompt)
        self.assertIn("RUNBOOK", prompt)
        self.assertIn("REPORT", self.published()["Message"])
        h.handler({"Records": [{"Sns": {"Message": self.published()["Message"]}}]}, None)
        self.aws["sns"].publish.assert_called_once()

    def test_free_mode_sends_evidence_and_runbook_advice_without_ai(self):
        with mock.patch.dict(os.environ, {"PROVIDER": "none"}), mock.patch.object(h, "ask_claude") as ask:
            h.handler(sns(), None)
        ask.assert_not_called()
        self.assertEqual("Incident report: ngo-prod-backend-errors", self.published()["Subject"])
        self.assertIn("WHAT TO DO (docs/runbook.md): Read the logs.", self.published()["Message"])
        self.assertIn("SEVERE boom [email]", self.published()["Message"])

    def test_recovery_and_other_messages_are_ignored(self):
        h.handler(sns("OK"), None)
        h.handler({"Records": [{"Sns": {"Message": "hello"}}, {"Sns": {"Message": "[1]"}}]}, None)
        self.aws["sns"].publish.assert_not_called()
        self.aws["dynamodb"].update_item.assert_not_called()

    def test_daily_limit_stops_the_ai_call(self):
        self.aws["dynamodb"].update_item.side_effect = ClientError(
            {"Error": {"Code": "ConditionalCheckFailedException"}}, "UpdateItem")
        with mock.patch.object(h, "ask_claude") as ask:
            h.handler(sns(), None)
        ask.assert_not_called()
        self.aws["sns"].publish.assert_not_called()

    def test_evidence_is_emailed_when_the_ai_fails(self):
        with mock.patch.object(h, "ask_claude", side_effect=RuntimeError("down")):
            h.handler(sns(), None)
        self.assertIn("SEVERE boom [email]", self.published()["Message"])
        self.assertIn("AI unavailable", self.published()["Subject"])

    def test_one_broken_source_does_not_stop_the_rest(self):
        def broken(name, now):
            raise OSError("no route for a@b.com")
        with mock.patch.object(h, "SOURCES", [("bad", broken), ("good", lambda n, t: "fine")]):
            evidence = h.collect("ngo-prod", datetime.now(timezone.utc))
        self.assertEqual("fine", evidence["good"])
        self.assertEqual("Unavailable: OSError: no route for [email]", evidence["bad"])

    def test_refusal_or_empty_answer_counts_as_failure(self):
        for answer in (reply(stop="refusal"), reply(text="")):
            with mock.patch.object(h.anthropic, "Anthropic") as client:
                client.return_value.beta.messages.create.return_value = answer
                with self.assertRaises(RuntimeError):
                    h.ask_claude("p")

    def test_both_providers(self):
        with mock.patch.object(h.anthropic, "Anthropic") as client:
            client.return_value.beta.messages.create.return_value = reply("A")
            self.assertEqual("A", h.ask_claude("p"))
        with mock.patch.object(h.anthropic, "AnthropicBedrock") as client, \
                mock.patch.dict(os.environ, {"PROVIDER": "bedrock"}):
            client.return_value.messages.create.return_value = reply("B")
            self.assertEqual("B", h.ask_claude("p"))
            self.assertEqual("global.anthropic.claude-opus-5-5",
                             client.return_value.messages.create.call_args.kwargs["model"])

    def test_log_reader_keeps_the_newest_lines_and_says_what_is_missing(self):
        events = [{"timestamp": i * 1000, "message": f"line{i}\n"} for i in range(h.MAX_LOG_LINES + 5)]
        self.aws["logs"].filter_log_events.side_effect = [
            {"events": events[:50], "nextToken": "t"}, {"events": events[50:]}]
        text = h.backend_logs("ngo-prod", datetime.now(timezone.utc))
        self.assertTrue(text.startswith("(5 older matching lines left out)"))
        self.assertTrue(text.endswith(f"line{h.MAX_LOG_LINES + 4}"))


if __name__ == "__main__":
    unittest.main()
