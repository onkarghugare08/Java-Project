<%--
    Document   : food_listing
    Created on : 12 Jan, 2024, 7:29:18 PM
    Author     : Onkar
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Donate food | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/donor_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Donate food</h1>
            <p>Tell us what you have to give. Next, you&rsquo;ll pick a time for our volunteers to collect it.</p>
        </div>

        <form class="panel narrow" action="Food_Listing" method="POST">
                <%= csrfInput(session) %>
            <div class="form-grid">
                <div class="field half">
                    <label for="txt_name">Your name <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_name" name="txt_name" maxlength="50" placeholder="e.g. Sunita Patil" autocomplete="name" required>
                </div>
                <div class="field half">
                    <label for="txt_food">What food is it?</label>
                    <input type="text" id="txt_food" name="txt_food" maxlength="50" placeholder="e.g. Rice and dal">
                </div>

                <fieldset class="field">
                    <legend class="legend">Type of food</legend>
                    <div class="choices">
                        <label class="choice"><input type="checkbox" name="checkbox" value="Veg"> Veg</label>
                        <label class="choice"><input type="checkbox" name="checkbox" value="Non-veg"> Non-veg</label>
                        <label class="choice"><input type="checkbox" name="checkbox" value="Packed"> Packed</label>
                        <label class="choice"><input type="checkbox" name="checkbox" value="Fresh"> Freshly cooked</label>
                    </div>
                </fieldset>

                <div class="field half">
                    <label for="txt_num">How many servings? <span class="req" aria-hidden="true">*</span></label>
                    <input type="text" id="txt_num" name="txt_num" inputmode="numeric" placeholder="e.g. 25" onkeypress="return isNumber(event)" required>
                </div>
                <div class="field half">
                    <label for="txt_date">Good until <span class="req" aria-hidden="true">*</span></label>
                    <input type="date" id="txt_date" name="txt_date" min="<%= today() %>" required>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" name="btn_save" value="Submit">List this food</button>
                </div>
            </div>
        </form>
    </main>
</div>
</body>
</html>
