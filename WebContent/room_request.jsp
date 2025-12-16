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
            ps = con.prepareStatement("INSERT INTO room_requests(user_id, room_id, request_date) VALUES (?, ?, CURDATE())");
            ps.setInt(1, userId);
            ps.setInt(2, roomId);
            int result = ps.executeUpdate();
            msg = result > 0 ? "✅ Room request submitted successfully." : "❌ Request failed.";
        } catch (Exception e) {
            msg = "⚠️ Error: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Request Room</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Roboto', sans-serif; background-color: #f4f6fa; display: flex; justify-content: center; align-items: center; height: 100vh; }

        .container {
            background: #fff; padding: 30px; border-radius: 12px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.1); width: 100%; max-width: 450px; text-align: center;
        }

        h2 { margin-bottom: 25px; color: #2c3e50; font-weight: 500; }

        label { display: block; text-align: left; margin-bottom: 8px; font-weight: 500; }

        select, button {
            width: 100%; padding: 12px 15px; margin-bottom: 15px; border-radius: 6px; border: 1px solid #ccc; font-size: 16px;
        }

        select:focus { outline: none; border-color: #3498db; }

        button {
            background-color: #3498db; color: #fff; border: none; cursor: pointer; font-weight: 500; transition: 0.3s;
        }
        button:hover { background-color: #2980b9; }

        .message { font-size: 16px; color: green; margin-top: 10px; font-weight: 500; }

        @media (max-width: 480px) {
            .container { padding: 20px; }
            select, button { font-size: 14px; }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>🏠 Request a Room</h2>
        <form method="post">
            <label for="room_id">Select Room</label>
            <select name="room_id" id="room_id" required>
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
                        out.println("<option disabled>Error loading rooms</option>");
                    } finally {
                        if (rs != null) rs.close();
                        if (ps != null) ps.close();
                    }
                %>
            </select>
            <button type="submit">Submit Request</button>
        </form>
        <div class="message"><%= msg %></div>
    </div>
</body>
</html>
