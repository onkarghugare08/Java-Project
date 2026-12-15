<%--
    Document   : User_registration
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Create a donor account | Save Poor</title>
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
            <h1>Give from your own doorstep.</h1>
            <p>Homes, shops, hostels and caterers in Gadhinglaj taluka register once, then list food and clothes whenever they have some to spare.</p>
        </div>
    </aside>

    <main class="auth-main" id="main">
        <%@include file="/WEB-INF/jspf/flash.jspf" %>
        <form class="auth-form wide" action="Registration" method="POST">
                <%= csrfInput(session) %>
            <h2>Create a donor account</h2>
            <p class="hint">Takes about two minutes. Fields marked <span class="req">*</span> are required.</p>
            <div class="form-grid">
                <div class="field third">
                    <label for="txt_fnum">Registration no. <span class="req" aria-hidden="true">*</span></label>
                    <input type="number" id="txt_fnum" name="txt_fnum" placeholder="e.g. 1042" onkeypress="return isNumber(event)" required>
                </div>
                <div class="field two-thirds">
                    <label for="txt_owner">Your full name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_owner" name="txt_owner" maxlength="50" placeholder="e.g. Sunita Patil" autocomplete="name" required>
                </div>
                <div class="field">
                    <label for="txt_name">Organisation or household name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Patil Caterers" autocomplete="organization" required>
                </div>
                <div class="field">
                    <label for="txt_add">Address <span class="req" aria-hidden="true">*</span></label>
                    <textarea id="txt_add" name="txt_add" maxlength="100" rows="3" placeholder="House no. and street near a landmark" autocomplete="street-address" required></textarea>
                </div>
                <div class="field half">
                    <label for="txt_dist">District</label>
                    <select id="txt_dist" name="txt_dist">
                        <option>Kolhapur</option>
                    </select>
                </div>
                <div class="field half">
                    <label for="txt_tal">Taluka</label>
                    <select id="txt_tal" name="txt_tal">
                        <option>Gadhinglaj</option>
                    </select>
                </div>
                <div class="field half">
                    <label for="txt_email">Email <span class="req" aria-hidden="true">*</span></label>
                    <input type="email" id="txt_email" name="txt_email" maxlength="50" placeholder="you@example.com" autocomplete="email" required>
                </div>
                <div class="field half">
                    <label for="txt_num">Mobile number <span class="req" aria-hidden="true">*</span></label>
                    <input type="tel" id="txt_num" name="txt_num" placeholder="10 digits, e.g. 9876543210" autocomplete="tel-national" onkeypress="return isNumber(event)" pattern="[6-9][0-9]{9}" inputmode="numeric" maxlength="10" minlength="10" title="A 10-digit mobile number, without +91" required>
                </div>
                <div class="field">
                    <label for="txt_password">Password <span class="req" aria-hidden="true">*</span></label>
                    <input type="password" id="txt_password" name="txt_password" placeholder="At least 8 characters" autocomplete="new-password" minlength="8" maxlength="100" required>
                    <p class="help">At least 8 characters. A short sentence you&rsquo;ll remember works well.</p>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-leaf" name="btn_save" value="Signup">Create account</button>
                    <a class="btn btn-quiet" href="index.html">Cancel</a>
                </div>
            </div>
            <p class="auth-switch">Already registered? <a href="User_login.jsp">Sign in</a></p>
        </form>
    </main>
</div>
</body>
</html>
