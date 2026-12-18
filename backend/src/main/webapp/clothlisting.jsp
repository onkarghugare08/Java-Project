<%--
    Document   : clothlisting
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Donate clothes | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Donate clothes</h1>
            <p>Clean clothes in wearable condition help the most. Next, you&rsquo;ll pick a time for us to collect them.</p>
        </div>

        <form class="panel narrow" action="Clothes_listing" method="POST">
                <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field">
                    <label for="txt_name">Your name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Sunita Patil" autocomplete="name" required>
                </div>

                <fieldset class="field">
                    <legend class="legend">Who are they for?</legend>
                    <div class="choices">
                        <label class="choice"><input type="checkbox" name="checkbox" value="Mens"> Men</label>
                        <label class="choice"><input type="checkbox" name="checkbox" value="Childrens"> Children</label>
                        <label class="choice"><input type="checkbox" name="checkbox" value="All"> Everyone</label>
                    </div>
                </fieldset>

                <div class="field two-thirds">
                    <label for="txt_item">What clothes are they? <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_item" name="txt_item" maxlength="50" placeholder="e.g. Shirts and sarees" required>
                </div>
                <div class="field third">
                    <label for="txt_qun">How many pieces? <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_qun" name="txt_qun" inputmode="numeric" placeholder="e.g. 12" onkeypress="return isNumber(event)" required>
                </div>

                <fieldset class="field">
                    <legend class="legend">Condition</legend>
                    <div class="choices">
                        <label class="choice"><input type="checkbox" name="txt_check" value="New"> New</label>
                        <label class="choice"><input type="checkbox" name="txt_check" value="Gently Used"> Gently used</label>
                        <label class="choice"><input type="checkbox" name="txt_check" value="Well-Worn"> Well-worn</label>
                    </div>
                </fieldset>

                <div class="field">
                    <label for="txt_add">Anything we should know? <span class="req" aria-hidden="true">*</span></label>
                    <textarea id="txt_add" name="txt_add" maxlength="100" rows="3" placeholder="Sizes and colours" required></textarea>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="btn_save" value="Submit">List these clothes</button>
                </div>
            </div>
        </form>
    </main>
</div>
</body>
</html>
