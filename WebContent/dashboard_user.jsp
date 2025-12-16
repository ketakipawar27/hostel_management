<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>

<%
    // Handle logout action
    if ("logout".equals(request.getParameter("action"))) {
        session.invalidate();
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = session.getAttribute("user_id") != null ? (Integer) session.getAttribute("user_id") : -1;
    if (userId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }

    String roomNo = "-", roomType = "-", complaint = "-", requestStatus = "-";
    boolean hasRoom = false;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        ps = con.prepareStatement("SELECT r.room_number, r.seater FROM rooms r JOIN registrations reg ON r.id = reg.room_id WHERE reg.user_id=?");
        ps.setInt(1, userId);
        rs = ps.executeQuery();
        if (rs.next()) {
            roomNo = rs.getString("room_number");
            roomType = rs.getInt("seater") == 1 ? "Single" : "Double";
            hasRoom = true;
        }
        rs.close();

        ps = con.prepareStatement("SELECT complaint FROM complaints WHERE user_id=? ORDER BY id DESC LIMIT 1");
        ps.setInt(1, userId);
        rs = ps.executeQuery();
        if (rs.next()) {
            complaint = rs.getString("complaint");
        }
        rs.close();

        ps = con.prepareStatement("SELECT status FROM room_requests WHERE user_id=? ORDER BY id DESC LIMIT 1");
        ps.setInt(1, userId);
        rs = ps.executeQuery();
        if (rs.next()) {
            requestStatus = rs.getString("status");
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>User Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Roboto', sans-serif; background-color: #f4f6fa; color: #333; }

        /* Sidebar */
        .sidebar {
            width: 220px; height: 100vh; position: fixed; top: 0; left: 0;
            background-color: #2c3e50; color: #fff; display: flex; flex-direction: column;
            padding-top: 40px; transition: all 0.3s ease;
        }
        .sidebar h2 { text-align: center; margin-bottom: 40px; font-size: 24px; }
        .sidebar a {
            display: block; padding: 15px 25px; color: #fff; text-decoration: none;
            font-weight: 500; border-radius: 5px; margin: 5px 10px; transition: all 0.3s ease;
        }
        .sidebar a:hover { background-color: #34495e; transform: translateX(5px); }
        .logout-btn {
            margin-top: auto;
            background-color: #e74c3c;
            text-align: center;
        }
        .logout-btn:hover {
            background-color: #c0392b;
            transform: none;
        }

        /* Main Content */
        .main { margin-left: 220px; padding: 30px 40px; transition: all 0.3s ease; }
        .header { font-size: 26px; margin-bottom: 30px; color: #2c3e50; font-weight: 500; }

        /* Cards */
        .cards { display: flex; gap: 20px; flex-wrap: wrap; }
        .card {
            flex: 1; min-width: 200px; background-color: #3498db; color: white;
            padding: 25px; border-radius: 12px; box-shadow: 0 6px 15px rgba(0,0,0,0.1);
            text-align: center; transition: transform 0.3s;
        }
        .card:hover { transform: translateY(-5px); }
        .card h3 { margin: 0; font-size: 18px; font-weight: 500; }
        .card p { font-size: 22px; margin-top: 12px; font-weight: 700; }

        /* Action Buttons */
        .actions { margin-top: 30px; display: flex; flex-wrap: wrap; gap: 15px; }
        .btn {
            display: inline-block; padding: 12px 22px; background-color: #2ecc71;
            color: white; text-decoration: none; border-radius: 8px; font-weight: 500;
            transition: 0.3s;
        }
        .btn:hover { background-color: #27ae60; }
        .btn-danger { background-color: #e74c3c; }
        .btn-danger:hover { background-color: #c0392b; }

        /* Responsive */
        @media (max-width: 768px) {
            .sidebar { width: 60px; padding-top: 20px; }
            .sidebar h2 { display: none; }
            .sidebar a { padding: 12px 10px; font-size: 14px; }
            .main { margin-left: 60px; padding: 20px; }
            .header { font-size: 22px; }
        }
        @media (max-width: 480px) {
            .cards { flex-direction: column; gap: 15px; }
            .card { font-size: 14px; padding: 20px; }
        }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>HOSTEL FLOW</h2>
        <a href="dashboard_user.jsp">👤 Dashboard</a>
        <a href="complaint_register.jsp">⚠️ Lodge Complaint</a>
        <a href="complaint_status.jsp">📄 Complaint Status</a>
        <a href="feedback_submit.jsp">💬 Submit Feedback</a>
        
        <a href="dashboard_user.jsp?action=logout" class="logout-btn">🚪 Logout</a>
    </div>

    <div class="main">
        <div class="header">Welcome, Student</div>

        <div class="cards">
            <div class="card">
                <h3>Room Number</h3>
                <p><%= roomNo %></p>
            </div>
            <div class="card">
                <h3>Room Type</h3>
                <p><%= roomType %></p>
            </div>
            <div class="card">
                <h3>Latest Complaint</h3>
                <p><%= complaint %></p>
            </div>
            <div class="card">
                <h3>Room Request Status</h3>
                <p><%= requestStatus %></p>
            </div>
        </div>

        <div class="actions">
            <% if (hasRoom) { %>
                <a href="update_room.jsp" class="btn">🔄 Update Room</a>
                <a href="leave_room.jsp" class="btn btn-danger">🚪 Leave Room</a>
            <% } else { %>
                <a href="registration.jsp" class="btn">📥 Request Room</a>
            <% } %>
            <a href="complaint_register.jsp" class="btn">⚠️ Lodge Complaint</a>
        </div>
    </div>
</body>
</html>
