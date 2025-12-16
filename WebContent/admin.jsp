<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    String msg = "";
    int adminId = session.getAttribute("admin_id") != null ? (Integer) session.getAttribute("admin_id") : -1;

    if (adminId == -1) {
        response.sendRedirect("login.jsp");
        return;
    }

    String name = "", email = "";

    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        ps = con.prepareStatement("SELECT name, email FROM admin WHERE id=?");
        ps.setInt(1, adminId);
        rs = ps.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            email = rs.getString("email");
        }
    } catch (Exception e) {
        msg = "Error loading profile: " + e.getMessage();
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String newName = request.getParameter("name");
        String newEmail = request.getParameter("email");
        String newPassword = request.getParameter("password");

        try {
            ps = con.prepareStatement("UPDATE admin SET name=?, email=?, password=? WHERE id=?");
            ps.setString(1, newName);
            ps.setString(2, newEmail);
            ps.setString(3, newPassword);
            ps.setInt(4, adminId);
            int updated = ps.executeUpdate();
            if (updated > 0) {
                msg = "Profile updated successfully.";
                name = newName;
                email = newEmail;
            } else {
                msg = "Update failed.";
            }
        } catch (Exception e) {
            msg = "Error updating profile: " + e.getMessage();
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
    <title>Admin Profile</title>
    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(to right, #d7e1ec, #f5f7fa);
        }

        .container {
            width: 420px;
            margin: 100px auto;
            padding: 30px;
            background-color: #ffffff;
            border-radius: 8px;
            box-shadow: 0 8px 16px rgba(0,0,0,0.1);
            text-align: center;
        }

        h2 {
            margin-bottom: 25px;
            font-size: 22px;
            color: #2c3e50;
        }

        label {
            display: block;
            margin-top: 10px;
            color: #555;
            text-align: left;
        }

        input[type="text"],
        input[type="email"],
        input[type="password"] {
            width: 100%;
            padding: 10px;
            margin-top: 5px;
            border: 1px solid #ccc;
            border-radius: 4px;
            box-sizing: border-box;
        }

        button {
            width: 100%;
            padding: 12px;
            margin-top: 15px;
            background-color: #3498db;
            border: none;
            color: white;
            font-size: 16px;
            border-radius: 5px;
            cursor: pointer;
        }

        button:hover {
            background-color: #2980b9;
        }

        .message {
            margin-top: 15px;
            color: green;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>👤 Admin Profile</h2>
        <form method="post">
            <label>Name</label>
            <input type="text" name="name" value="<%= name %>" required>

            <label>Email</label>
            <input type="email" name="email" value="<%= email %>" required>

            <label>New Password</label>
            <input type="password" name="password" required>

            <button type="submit">Update Profile</button>
        </form>
        <p class="message"><%= msg %></p>
    </div>
</body>
</html>