<%--
    Document   : Admin_Clothlisting_view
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
    <title>Clothes donations | Save Poor</title>
    <%@include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<div class="app">
    <%@include file="/WEB-INF/jspf/admin_sidebar.jspf" %>
    <main class="app-main" id="main">
        <div class="page-head">
            <h1>Clothes donations</h1>
            <p>Everything donors have listed. Edit any cell, then choose Save on that row.</p>
        </div>

        <div class="table-wrap">
        <table class="data-table">
          <thead>
          <tr>
            <th scope="col">No.</th>
            <th scope="col">Donor</th>
            <th scope="col">Phone</th>
            <th scope="col">For</th>
            <th scope="col">Clothes</th>
            <th scope="col">Condition</th>
            <th scope="col">Pieces</th>
            <th scope="col">Details</th>
            <th scope="col"><span class="visually-hidden">Actions</span></th>
          </tr>
          </thead>
          <tbody>
<%
    int rows = 0;
    String loadError = null;
    try (Connection cn = Db.open(application);
         PreparedStatement ps = cn.prepareStatement("select * from clothes order by s_id desc")) {
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                rows++;
                String rowId = rs.getString("s_id");
                String formId = "row-" + esc(rowId);
%>
          <tr>
            <td class="cell-id"><%= esc(rowId) %></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="txt_name" value="<%= esc(rs.getString("name")) %>" aria-label="Donor, row <%= esc(rowId) %>"></td>
            <td><a href="tel:<%= esc(rs.getString("contact")) %>"><%= esc(rs.getString("contact")) %></a></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="checkbox" value="<%= esc(rs.getString("typeclothes")) %>" aria-label="For, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="txt_item" value="<%= esc(rs.getString("item")) %>" aria-label="Clothes, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input" form="<%= formId %>" type="text" name="txt_check" value="<%= esc(rs.getString("condcloth")) %>" aria-label="Condition, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input short" form="<%= formId %>" type="text" name="txt_qun" value="<%= esc(rs.getString("qun")) %>" aria-label="Pieces, row <%= esc(rowId) %>"></td>
            <td><input class="cell-input long" form="<%= formId %>" type="text" name="txt_add" value="<%= esc(rs.getString("detail")) %>" aria-label="Details, row <%= esc(rowId) %>"></td>
            <td class="row-actions">
                <form id="<%= formId %>" action="Clothes_listing" method="POST">
                    <%= csrfInput(session) %>
                    <input type="hidden" name="txt_id" value="<%= esc(rowId) %>">
                    <button type="submit" class="btn btn-sm btn-quiet" name="btn_save" value="Update">Save</button>
                    <button type="submit" class="btn btn-sm btn-danger" name="btn_save" value="Delete" data-confirm="Delete this clothes donation? This can&#39;t be undone.">Delete</button>
                </form>
            </td>
          </tr>
<%
            }
        }
    } catch (Exception ex) {
        application.log("Could not load Admin_Clothlisting_view", ex);
        loadError = String.valueOf(ex.getMessage());
    }
    if (loadError != null) {
%>
          <tr class="empty error">
            <td colspan="9">
                <p>This list couldn&rsquo;t be loaded. Check that PostgreSQL is running and that the ngo_system database exists (tables are created by the backend at startup).</p>
                <p class="help">Details: <%= esc(loadError) %></p>
            </td>
          </tr>
<%  } else if (rows == 0) { %>
          <tr class="empty">
            <td colspan="9">
                <p>No clothes have been listed yet.</p>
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
