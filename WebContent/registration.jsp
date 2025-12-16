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
        body {
            font-family: 'Roboto', sans-serif;
            background: linear-gradient(135deg, #e0f7fa, #f5f7fa);
            display: flex; justify-content: center; align-items: center;
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            background: #fff;
            padding: 40px 30px;
            border-radius: 15px;
            box-shadow: 0 12px 25px rgba(0,0,0,0.12);
            width: 100%;
            max-width: 480px;
            text-align: center;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .container:hover {
            transform: translateY(-5px);
            box-shadow: 0 16px 30px rgba(0,0,0,0.15);
        }

        h2 {
            margin-bottom: 30px;
            color: #2c3e50;
            font-weight: 600;
            font-size: 26px;
        }

        label {
            display: block;
            text-align: left;
            margin-bottom: 8px;
            font-weight: 500;
            color: #555;
            font-size: 15px;
        }

        select {
            width: 100%;
            padding: 12px 15px;
            margin-bottom: 20px;
            border-radius: 8px;
            border: 1px solid #ccc;
            font-size: 16px;
            transition: border-color 0.3s ease;
        }
        select:focus { outline: none; border-color: #3498db; }

        button {
            width: 100%;
            padding: 14px;
            border: none;
            border-radius: 8px;
            background-color: #3498db;
            color: #fff;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: background-color 0.3s ease, transform 0.2s ease;
        }
        button:hover {
            background-color: #2980b9;
            transform: scale(1.03);
        }

        .message {
            margin-top: 18px;
            font-size: 15px;
            font-weight: 500;
            color: <%= msg.contains("Error") || msg.contains("❌") ? "#e74c3c" : "#27ae60" %>;
        }

        @media (max-width: 480px) {
            .container { padding: 30px 20px; }
            select, button { font-size: 14px; padding: 12px; }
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
                        boolean hasRooms = false;
                        while (rs.next()) {
                            hasRooms = true;
                            int id = rs.getInt("id");
                            String number = rs.getString("room_number");
                            int seater = rs.getInt("seater");
                %>
                <option value="<%= id %>">Room <%= number %> - <%= seater == 1 ? "Single" : "Double" %></option>
                <%
                        }
                        if (!hasRooms) {
                            out.println("<option disabled>No rooms available</option>");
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
