<%--
    Document   : feedback
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Share feedback | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Share feedback</h1>
            <p>Tell us what went well or what we should fix. The team reads every message.</p>
        </div>

        <form class="panel narrow" action="Feedback_user" method="POST">
                <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field half">
                    <label for="txt_name">Your name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Sunita Patil" autocomplete="name" required>
                </div>
                <div class="field half">
                    <label for="txt_email">Email</label>
                    <input type="email" id="txt_email" name="txt_email" maxlength="50" placeholder="you@example.com" autocomplete="email">
                    <p class="help">Only if you&rsquo;d like a reply.</p>
                </div>
                <div class="field">
                    <label for="txt_mes">Your feedback</label>
                    <textarea id="txt_mes" name="txt_mes" maxlength="500" rows="5" placeholder="The pickup was on time"></textarea>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="btn_save" value="Submit">Send feedback</button>
                </div>
            </div>
        </form>
    </main>
</div>
</body>
</html>
