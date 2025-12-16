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
    ResultSet rs = null;
    String resolveId = request.getParameter("resolve");
    if (resolveId != null) {
        try {
            ps = con.prepareStatement("UPDATE complaints SET status='Resolved' WHERE id=?");
            ps.setInt(1, Integer.parseInt(resolveId));
            int result = ps.executeUpdate();
            msg = result > 0 ? "Complaint marked as resolved." : "Update failed.";
        } catch (Exception e) {
            msg = "Error resolving complaint: " + e.getMessage();
        } finally {
            if (ps != null) ps.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Complaints</title>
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
        .message { margin-bottom: 20px; color: green; font-weight: 500; }
        /* Table */
        table {
            width: 100%; border-collapse: collapse; margin-top: 10px; background: #fff;
            border-radius: 12px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.05);
        }
        th, td { padding: 12px; text-align: center; border-bottom: 1px solid #eee; }
        th { background-color: #3498db; color: #fff; font-weight: 500; }
        tr:hover { background-color: #f1f6f9; }
        .status-pending { color: #fff; background-color: #e74c3c; padding: 5px 10px; border-radius: 12px; font-weight: 500; }
        .status-resolved { color: #fff; background-color: #2ecc71; padding: 5px 10px; border-radius: 12px; font-weight: 500; }
        .btn-resolve { color: #fff; background-color: #3498db; padding: 5px 10px; border-radius: 6px; text-decoration: none; font-weight: 500; transition: 0.3s; }
        .btn-resolve:hover { background-color: #2980b9; }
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
            table { font-size: 14px; }
            th, td { padding: 8px; }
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
        <div class="header">⚠️ Complaints</div>
        <div class="message"><%= msg %></div>
        <table>
            <tr>
                <th>ID</th>
                <th>User</th>
                <th>Room</th>
                <th>Complaint</th>
                <th>Status</th>
                <th>Date</th>
                <th>Action</th>
            </tr>
            <%
                Statement st = null;
                try {
                    st = con.createStatement();
                    rs = st.executeQuery(
                        "SELECT c.id, u.name, c.complaint, c.status, c.date_submitted, " +
                        "(SELECT r.room_number FROM registrations reg JOIN rooms r ON reg.room_id = r.id WHERE reg.user_id = c.user_id LIMIT 1) AS room_number " +
                        "FROM complaints c JOIN users u ON c.user_id = u.id ORDER BY c.id DESC"
                    );
                    while (rs.next()) {
                        String status = rs.getString("status");
                        String room = rs.getString("room_number");
                        if (room == null || room.trim().isEmpty()) {
                            room = "-";
                        }
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("name") %></td>
                <td><%= room %></td>
                <td><%= rs.getString("complaint") %></td>
                <td>
                    <% if ("Pending".equals(status)) { %>
                        <span class="status-pending">Pending</span>
                    <% } else { %>
                        <span class="status-resolved">Resolved</span>
                    <% } %>
                </td>
                <td><%= rs.getDate("date_submitted") %></td>
                <td>
                    <% if ("Pending".equals(status)) { %>
                        <a href="complaints.jsp?resolve=<%= rs.getInt("id") %>" class="btn-resolve">Resolve</a>
                    <% } else { %>
                        -
                    <% } %>
                </td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    out.println("<tr><td colspan='7'>Error loading complaints: " + e.getMessage() + "</td></tr>");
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