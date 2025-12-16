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
        try {
            // Get registration ID for the user
            ps = con.prepareStatement("SELECT id FROM registrations WHERE user_id=?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            int regId = -1;
            if (rs.next()) {
                regId = rs.getInt("id");
            }
            rs.close();
            ps.close();

            if (regId != -1) {
                // Delete dependent payments first
                ps = con.prepareStatement("DELETE FROM payments WHERE registration_id=?");
                ps.setInt(1, regId);
                ps.executeUpdate();
                ps.close();

                // Now delete registration
                ps = con.prepareStatement("DELETE FROM registrations WHERE id=?");
                ps.setInt(1, regId);
                int result = ps.executeUpdate();
                msg = result > 0 ? "You have successfully left your room." : "No active room assignment found.";
            } else {
                msg = "No active room assignment found.";
            }
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Leave Room</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma; background: #f5f7fa; margin: 0; padding: 0; }
        .container {
            width: 420px; margin: 100px auto; background: #fff;
            padding: 30px; border-radius: 8px;
            box-shadow: 0 8px 16px rgba(0,0,0,0.1); text-align: center;
        }
        h2 { margin-bottom: 25px; color: #2c3e50; }
        button {
            width: 100%; padding: 12px; background-color: #e74c3c;
            color: white; border: none; font-size: 16px;
            border-radius: 5px; cursor: pointer;
        }
        button:hover { background-color: #c0392b; }
        .message { margin-top: 15px; color: green; }
    </style>
</head>
<body>
    <div class="container">
        <h2>🚪 Leave Room</h2>
        <form method="post">
            <button type="submit">Confirm Leave</button>
        </form>
        <p class="message"><%= msg %></p>
    </div>
</body>
</html>