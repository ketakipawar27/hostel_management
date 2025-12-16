<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int adminId = session.getAttribute("admin_id") != null ? (Integer) session.getAttribute("admin_id") : -1;
    if (adminId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }
    String msg = "";
    PreparedStatement ps = null;
    Statement st = null;
    ResultSet rs = null;
    // Add room
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String roomNumber = request.getParameter("room_number").trim();
        int seater = Integer.parseInt(request.getParameter("seater"));
        double fees = Double.parseDouble(request.getParameter("fees"));
        try {
            ps = con.prepareStatement("INSERT INTO rooms(room_number, seater, fees) VALUES (?, ?, ?)");
            ps.setString(1, roomNumber);
            ps.setInt(2, seater);
            ps.setDouble(3, fees);
            int result = ps.executeUpdate();
            msg = result > 0 ? "Room added successfully." : "Failed to add room.";
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
        }
    }
    // Delete room safely
    String deleteId = request.getParameter("delete");
    if (deleteId != null) {
        try {
            ps = con.prepareStatement("SELECT COUNT(*) FROM registrations WHERE room_id=?");
            ps.setInt(1, Integer.parseInt(deleteId));
            rs = ps.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                msg = "Cannot delete: Room is assigned to students.";
            } else {
                ps = con.prepareStatement("DELETE FROM rooms WHERE id=?");
                ps.setInt(1, Integer.parseInt(deleteId));
                ps.executeUpdate();
                msg = "Room deleted.";
            }
        } catch (Exception e) {
            msg = "Error deleting room: " + e.getMessage();
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Rooms</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        /* General */
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f4f6fa;
            color: #333;
        }
        /* Sidebar */
        .sidebar {
            width: 220px;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            background-color: #2c3e50;
            color: #fff;
            display: flex;
            flex-direction: column;
            padding-top: 40px;
            transition: all 0.3s ease;
        }
        .sidebar h2 {
            text-align: center;
            margin-bottom: 40px;
            font-size: 24px;
            letter-spacing: 1px;
        }
        .sidebar a {
            display: block;
            padding: 15px 25px;
            color: #fff;
            text-decoration: none;
            font-weight: 500;
            border-radius: 5px;
            margin: 5px 10px;
            transition: all 0.3s ease;
        }
        .sidebar a:hover {
            background-color: #34495e;
            transform: translateX(5px);
        }
        /* Main Content */
        .main {
            margin-left: 220px;
            padding: 30px 40px;
            transition: all 0.3s ease;
        }
        .header {
            font-size: 28px;
            margin-bottom: 30px;
            font-weight: 500;
            color: #2c3e50;
        }
        /* Form */
        form { margin-bottom: 30px; background: #fff; padding: 20px; border-radius: 12px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        label { display: block; margin-top: 10px; color: #555; font-weight: 500; }
        input, select { width: 100%; padding: 10px; margin-top: 5px; border: 1px solid #ccc; border-radius: 6px; }
        button { margin-top: 15px; padding: 12px 25px; background-color: #3498db; color: white; border: none; border-radius: 6px; cursor: pointer; font-weight: 500; transition: all 0.3s ease; }
        button:hover { background-color: #2980b9; }
        /* Message */
        .message { margin-top: 15px; color: green; font-weight: 500; }
        /* Table */
        table { width: 100%; border-collapse: collapse; margin-top: 20px; background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }
        th, td { padding: 12px; text-align: center; border-bottom: 1px solid #eee; }
        th { background-color: #3498db; color: #fff; font-weight: 500; }
        tr:hover { background-color: #f1f6f9; }
        .delete-btn { color: red; text-decoration: none; font-weight: 500; }
        /* Responsive */
        @media (max-width: 768px) {
            .sidebar {
                width: 60px;
                padding-top: 20px;
            }
            .sidebar h2 { display: none; }
            .sidebar a { padding: 12px 10px; font-size: 14px; }
            .main { margin-left: 60px; padding: 20px; }
            .header { font-size: 22px; }
        }
        @media (max-width: 480px) {
            form, table { font-size: 14px; }
            button { padding: 10px 20px; font-size: 14px; }
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>HOSTEL FLOW</h2>
        <a href="dashboard_admin.jsp">📊 Dashboard</a>
        <a href="room.jsp">🏠 Rooms</a>
        <a href="manage_registration.jsp">👥 Students</a>
        <a href="complaints.jsp">⚠️ Complaints</a>
        <a href="room_requests_admin.jsp">📥 Requests</a>
    </div>
    <div class="main">
        <div class="header">🏠 Add New Room</div>
        <form method="post">
            <label>Room Number</label>
            <input type="text" name="room_number" required>
            <label>Seater</label>
            <select name="seater" required>
                <option value="1">Single</option>
                <option value="2">Double</option>
            </select>
            <label>Fees</label>
            <input type="number" step="0.01" name="fees" required>
            <button type="submit">Add Room</button>
        </form>
        <div class="message"><%= msg %></div>
        <div class="header">📋 Existing Rooms</div>
        <table>
            <tr>
                <th>ID</th>
                <th>Room Number</th>
                <th>Seater</th>
                <th>Fees</th>
                <th>Action</th>
            </tr>
            <%
                try {
                    st = con.createStatement();
                    rs = st.executeQuery("SELECT * FROM rooms");
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("room_number") %></td>
                <td><%= rs.getInt("seater") %></td>
                <td><%= rs.getDouble("fees") %></td>
                <td><a href="room.jsp?delete=<%= rs.getInt("id") %>" class="delete-btn">Delete</a></td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    out.println("<tr><td colspan='5'>Error loading rooms: " + e.getMessage() + "</td></tr>");
                } finally {
                    if (rs != null) rs.close();
                    if (st != null) st.close();
                    if (con != null) con.close();
                }
            %>
        </table>
    </div>
</body>
</html>