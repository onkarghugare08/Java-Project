<%--
    Document   : User_login
    Created on : 10 Jan, 2024, 7:59:58 PM
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sign in to donate | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="auth">
    <aside class="auth-brand">
        <div>
            <div class="toran" aria-hidden="true"></div>
            <a class="brand" href="index.html"><img src="assets/images/logo.png" alt=""> Save Poor</a>
        </div>
        <div class="auth-pitch">
            <h1>Good to see you again.</h1>
            <p>List food or clothes you can spare, pick a time, and a volunteer from Gadhinglaj comes to your door to collect it.</p>
        </div>
    </aside>

    <main class="auth-main" id="main">
        <%@include file="/WEB-INF/jspf/flash.jspf" %>
        <form class="auth-form" action="UserLogin" method="POST">
                <%= csrfInput(session) %>
            <h2>Sign in to donate</h2>
            <p class="hint">Use the email you registered with.</p>
            <div class="form-grid">
                <div class="field">
                    <label for="txt_email">Email <span class="req" aria-hidden="true">*</span></label>
                    <input type="email" id="txt_email" name="txt_email" maxlength="50" placeholder="you@example.com" autocomplete="username" required>
                </div>
                <div class="field">
                    <label for="txt_pass">Password <span class="req" aria-hidden="true">*</span></label>
                    <input type="password" id="txt_pass" name="txt_pass" autocomplete="current-password" required>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-leaf btn-block" name="btn_save" value="Login">Sign in</button>
                </div>
            </div>
            <p class="auth-switch">New to Save Poor? <a href="User_registration.jsp">Create a donor account</a></p>
        </form>
    </main>
</div>
</body>
</html>
