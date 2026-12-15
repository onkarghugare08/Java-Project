<%--
    Document   : login
    Created on : 10 Jan, 2024, 7:59:58 PM
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Staff sign in | Save Poor</title>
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
            <h1>Today&rsquo;s pickups are waiting.</h1>
            <p>See what donors have listed, confirm pickup times, and read the notes that come back from the families and homes you serve.</p>
        </div>
    </aside>

    <main class="auth-main" id="main">
        <%@include file="/WEB-INF/jspf/flash.jspf" %>
        <form class="auth-form" action="Login" method="POST">
                <%= csrfInput(session) %>
            <h2>Staff sign in</h2>
            <p class="hint">For Save Poor team members managing donations and pickups.</p>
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
            <p class="auth-switch">Want to donate instead? <a href="User_login.jsp">Sign in as a donor</a></p>
        </form>
    </main>
</div>
</body>
</html>
