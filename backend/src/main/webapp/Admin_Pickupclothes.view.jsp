<%--
    Document   : Admin_Pickupclothes.view
    Author     : Onkar
--%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="ngo.Auth"%>
<%@page import="ngo.Db"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Clothes pickups | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/admin_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Clothes pickups</h1>
            <p>Pickups donors have booked. Call the donor before you go, and change the time here if you reschedule.</p>
        </div>

        <div class="table-wrap">
        <table class="data-table">
          <thead>
          <tr>
            <th scope="col">No.</th>
            <th scope="col">Donor</th>
            <th scope="col">Phone</th>
            <th scope="col">Date</th>
            <th scope="col">Time</th>
            <th scope="col">Address</th>
            <th scope="col"><span class="visually-hidden">Actions</span></th>
          </tr>
          </thead>
          <tbody>
<%
    int rows = 0;
    String loadError = null;
    try (Connection cn = Db.open(application);
         PreparedStatement ps = cn.prepareStatement("select * from pickup_clothes order by dat, tim")) {
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                rows++;
                String rowId = rs.getString("s_id");
                String formId = "row-" + esc(rowId);
%>
          <tr>
            <td class="cell-id"><%= esc(rowId) %></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="txt_name" value="<%= esc(rs.getString("fullname")) %>" aria-label="Donor, row <%= esc(rowId) %>"></td>
            <td><a href="tel:<%= esc(rs.getString("contact")) %>"><%= esc(rs.getString("contact")) %></a></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="txt_date" value="<%= esc(rs.getString("dat")) %>" aria-label="Date, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input short" form="<%= formId %>" type="text" name="txt_time" value="<%= esc(rs.getString("tim")) %>" aria-label="Time, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input long" form="<%= formId %>" type="text" name="txt_address" value="<%= esc(rs.getString("address")) %>" aria-label="Address, row <%= esc(rowId) %>"></td>
            <td class="row-actions">
                <form id="<%= formId %>" action="Pickup_clothes" method="POST">
                    <%= csrfInput(session) %>
                    <input type="hidden" name="txt_id" value="<%= esc(rowId) %>">
                    <button type="submit" class="btn btn-sm btn-quiet" name="btn_save" value="Update">Save</button>
                    <button type="submit" class="btn btn-sm btn-danger" name="btn_save" value="Delete" data-confirm="Delete this pickup? This can&#39;t be undone.">Delete</button>
                </form>
            </td>
          </tr>
<%
            }
        }
    } catch (Exception ex) {
        application.log("Could not load Admin_Pickupclothes.view", ex);
        loadError = String.valueOf(ex.getMessage());
    }
    if (loadError != null) {
%>
          <tr class="empty error">
            <td colspan="7">
                <p>This list couldn&rsquo;t be loaded. Check that PostgreSQL is running and that the ngo_system database exists (tables are created by the backend at startup).</p>
                <p class="help">Details: <%= esc(loadError) %></p>
            </td>
          </tr>
<%  } else if (rows == 0) { %>
          <tr class="empty">
            <td colspan="7">
                <p>No clothes pickups are booked.</p>
            </td>
          </tr>
<%  } %>
          </tbody>
        </table>
        </div>
    <p class="table-note">Changes are saved one row at a time.</p>
    </main>
</div>
</body>
</html>
