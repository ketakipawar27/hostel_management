<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    int adminId = session.getAttribute("admin_id") != null ? (Integer) session.getAttribute("admin_id") : -1;
    if (adminId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }

    int totalRooms = 0, totalStudents = 0, totalComplaints = 0, availableSeats = 0, pendingRequests = 0;
    Statement st = null;
    ResultSet rs = null;

    try {
        st = con.createStatement();

        rs = st.executeQuery("SELECT COUNT(*) FROM rooms");
        if (rs.next()) totalRooms = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM registrations");
        if (rs.next()) totalStudents = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='Pending'");
        if (rs.next()) totalComplaints = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT SUM(seater) - (SELECT COUNT(*) FROM registrations) FROM rooms");
        if (rs.next()) availableSeats = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM room_requests WHERE status='Pending'");
        if (rs.next()) pendingRequests = rs.getInt(1);
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        if (rs != null) rs.close();
        if (st != null) st.close();
        if (con != null) con.close();
    }

    // Handle Logout
    if ("logout".equals(request.getParameter("action"))) {
        session.invalidate();
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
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

        /* Logout Button */
        .logout-btn {
            margin-top: auto;
            margin: 30px 15px;
            padding: 12px;
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            text-align: center;
            border-radius: 8px;
            font-weight: 500;
            text-decoration: none;
            color: #fff;
            transition: background 0.3s ease, transform 0.2s ease;
        }

        .logout-btn:hover {
            background: linear-gradient(135deg, #ff5c5c, #e74c3c);
            transform: translateY(-3px);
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

        /* Cards */
        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }

        .card {
            background: linear-gradient(135deg, #3498db, #2980b9);
            color: #fff;
            padding: 25px 20px;
            border-radius: 12px;
            box-shadow: 0 8px 15px rgba(0,0,0,0.1);
            text-align: center;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 20px rgba(0,0,0,0.15);
        }

        .card h3 {
            font-size: 16px;
            margin-bottom: 10px;
        }

        .card p {
            font-size: 32px;
            font-weight: bold;
        }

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
            .cards { grid-template-columns: 1fr; }
            .card p { font-size: 28px; }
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

        <!-- Logout Button -->
        <a href="dashboard_admin.jsp?action=logout" class="logout-btn">🚪 Logout</a>
    </div>

    <div class="main">
        <div class="header">Welcome, Admin</div>
        <div class="cards">
            <div class="card">
                <h3>Total Rooms</h3>
                <p><%= totalRooms %></p>
            </div>
            <div class="card">
                <h3>Registered Students</h3>
                <p><%= totalStudents %></p>
            </div>
            <div class="card">
                <h3>New Complaints</h3>
                <p><%= totalComplaints %></p>
            </div>
            <div class="card">
                <h3>Available Seats</h3>
                <p><%= availableSeats %></p>
            </div>
            <div class="card">
                <h3>Pending Requests</h3>
                <p><%= pendingRequests %></p>
            </div>
        </div>
    </div>
</body>
</html>
