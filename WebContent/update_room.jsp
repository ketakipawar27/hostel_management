<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int userId = session.getAttribute("user_id") != null ? (Integer) session.getAttribute("user_id") : -1;
    if (userId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }

    String msg = "";
    PreparedStatement ps = null;
    ResultSet rs = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        int roomId = Integer.parseInt(request.getParameter("room_id"));

        try {
            ps = con.prepareStatement("INSERT INTO room_requests(user_id, room_id, request_date, status) VALUES (?, ?, CURDATE(), 'Pending')");
            ps.setInt(1, userId);
            ps.setInt(2, roomId);
            int result = ps.executeUpdate();
            msg = result > 0 ? "New room request submitted." : "Request failed.";
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Room</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma; background: #f5f7fa; margin: 0; padding: 0; }
        .container { width: 420px; margin: 100px auto; background: #fff; padding: 30px; border-radius: 8px; box-shadow: 0 8px 16px rgba(0,0,0,0.1); text-align: center; }
        h2 { margin-bottom: 25px; color: #2c3e50; }
        label, select, button { display: block; width: 100%; margin-top: 10px; }
        select, button { padding: 10px; border-radius: 4px; border: 1px solid #ccc; }
        button { background-color: #3498db; color: white; border: none; cursor: pointer; }
        button:hover { background-color: #2980b9; }
        .message { margin-top: 15px; color: green; }
    </style>
</head>
<body>
    <div class="container">
        <h2>🔄 Request Room Update</h2>
        <form method="post">
            <label>Select New Room</label>
            <select name="room_id" required>
                <%
                    try {
                        ps = con.prepareStatement("SELECT id, room_number, seater FROM rooms");
                        rs = ps.executeQuery();
                        while (rs.next()) {
                            int id = rs.getInt("id");
                            String number = rs.getString("room_number");
                            int seater = rs.getInt("seater");
                %>
                <option value="<%= id %>">Room <%= number %> - <%= seater == 1 ? "Single" : "Double" %></option>
                <%
                        }
                    } catch (Exception e) {
                        out.println("<option disabled>Error loading rooms: " + e.getMessage() + "</option>");
                    } finally {
                        if (rs != null) rs.close();
                        if (ps != null) ps.close();
                    }
                %>
            </select>
            <button type="submit">Submit Request</button>
        </form>
        <p class="message"><%= msg %></p>
    </div>
</body>
</html>