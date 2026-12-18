#!/usr/bin/env bash
# End-to-end smoke test.
#   Local Docker stack:  docker compose up -d --build && bash tests/smoke-test.sh
#   Live site:           BASE_URL=https://xxxx.cloudfront.net [FUNCTION_URL=https://....lambda-url...] bash tests/smoke-test.sh
# Locally it creates a throwaway donor and deletes it at the end. Against a live site
# it uses one fixed test donor (registered the first time), so it leaves nothing new behind.
set -u
BASE=${BASE_URL:-http://localhost:8080}
case "$BASE" in http://localhost*|http://127.0.0.1*) REMOTE=0 ;; *) REMOTE=1 ;; esac
JAR=$(mktemp); PASS=0; FAIL=0
if [ $REMOTE = 1 ]; then
    EMAIL="smoke-test@example.com"; PHONE="9000000001"; PASSWORD="smoke-test-donor-1"
    trap 'rm -f "$JAR"' EXIT
else
    EMAIL="smoke-$(date +%s)@example.com"; PHONE="9$(date +%s | tail -c 10)"; PASSWORD="smoke-pass-123"
    trap 'rm -f "$JAR"; docker compose exec -T database psql -q -U postgres -d ngo_system -c "delete from register where email='"'"'$EMAIL'"'"'" >/dev/null 2>&1' EXIT
fi

check() {  # check "name" expected actual
    if [ "$2" = "$3" ]; then PASS=$((PASS+1)); echo "  ok    $1"
    else FAIL=$((FAIL+1)); echo "  FAIL  $1 (expected $2, got $3)"; fi
}
code()     { curl -s -o /dev/null -w '%{http_code}' -b "$JAR" -c "$JAR" "$BASE$1"; }
redirect() { curl -s -o /dev/null -w '%{redirect_url}' -b "$JAR" -c "$JAR" "$@" | sed "s#^$BASE##"; }
token()    { curl -s -b "$JAR" -c "$JAR" "$BASE/$1" | grep -o 'name="csrf" value="[^"]*"' | head -1 | sed 's/.*value="//;s/"$//'; }
header()   { curl -s -D - -o /dev/null "$BASE$1" | tr -d '\r' | grep -i "^$2:" | cut -d' ' -f2-; }

echo "Frontend (static files from Nginx)"
check "about page"              200 "$(code /about.html)"
check "stylesheet"              200 "$(code /assets/css/savepoor.css)"
check "stylesheet is cached"    yes "$(header /assets/css/savepoor.css Cache-Control | grep -q 'max-age=604800' && echo yes || echo no)"
[ $REMOTE = 0 ] && check "no Nginx version leaked" "nginx" "$(header /about.html Server)"

echo "Backend (pages through the proxy)"
check "home page"               200 "$(code /)"
check "donor sign-in page"      200 "$(code /User_login.jsp)"
check "unknown page is 404"     404 "$(code /does-not-exist.jsp)"
check "clickjacking header"     DENY "$(header / X-Frame-Options)"
check "staff page needs login"  /login.jsp "$(redirect "$BASE/Admin_Foodlisting_view.jsp")"
check "donor page needs login"  /User_login.jsp "$(redirect "$BASE/food_listing.jsp")"
check "post without CSRF token is refused" /login.jsp \
      "$(redirect "$BASE/Login" -d 'btn_save=Login&txt_email=admin@gmail.com&txt_pass=1234')"

echo "Donor journey (backend + database)"
T=$(token User_registration.jsp)
GOT=$(redirect "$BASE/Registration" --data-urlencode "csrf=$T" \
      -d "btn_save=Signup&txt_fnum=1&txt_owner=Smoke+Test&txt_name=Home&txt_add=Pune&txt_dist=Pune&txt_tal=Haveli&txt_num=$PHONE" \
      --data-urlencode "txt_password=$PASSWORD" --data-urlencode "txt_email=$EMAIL")
# Live site: the fixed test donor already exists after the first run (form shown again).
[ $REMOTE = 1 ] && [ "$GOT" = /User_registration.jsp ] && GOT=/User_login.jsp
check "register"  /User_login.jsp "$GOT"
T=$(token User_login.jsp)
check "wrong password refused" /User_login.jsp "$(redirect "$BASE/UserLogin" --data-urlencode "csrf=$T" \
      -d "btn_save=Login&txt_pass=wrong-password" --data-urlencode "txt_email=$EMAIL")"
T=$(token User_login.jsp)
check "sign in"   /food_listing.jsp "$(redirect "$BASE/UserLogin" --data-urlencode "csrf=$T" \
      -d "btn_save=Login" --data-urlencode "txt_pass=$PASSWORD" --data-urlencode "txt_email=$EMAIL")"
check "my food listings" 200 "$(code /User_Foodlist.jsp)"
check "donor blocked from staff pages" /login.jsp "$(redirect "$BASE/Admin_Payments_view.jsp")"

if [ $REMOTE = 0 ]; then
    echo "Network isolation"
    docker compose exec -T frontend sh -c 'nc -z -w 3 database 5432' </dev/null >/dev/null 2>&1
    check "frontend cannot reach database" 1 "$?"
    docker compose exec -T database sh -c 'wget -q -T 3 -O /dev/null http://example.com' </dev/null >/dev/null 2>&1
    check "database has no internet" 1 "$?"
elif [ -n "${FUNCTION_URL:-}" ]; then
    echo "Backend only reachable through CloudFront"
    check "Lambda URL without CloudFront's secret" 403 "$(curl -s -o /dev/null -w '%{http_code}' "${FUNCTION_URL%/}/index.jsp")"
    check "health check still answers"             200 "$(curl -s -o /dev/null -w '%{http_code}' "${FUNCTION_URL%/}/health.txt")"
fi

echo; echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
