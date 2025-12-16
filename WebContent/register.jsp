<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    String msg = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String securityQuestion = request.getParameter("security_question");
        String securityAnswer = request.getParameter("security_answer").trim().toLowerCase();

        PreparedStatement ps = null;

        try {
            ps = con.prepareStatement("INSERT INTO users(name, email, password, security_question, security_answer) VALUES (?, ?, ?, ?, ?)");
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setString(4, securityQuestion);
            ps.setString(5, securityAnswer);

            int result = ps.executeUpdate();

            if (result > 0) {
                msg = "✅ Registration successful! You can now log in.";
            } else {
                msg = "❌ Registration failed. Please try again.";
            }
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
    <title>User Registration | Hostel Flow</title>
    <style>
        /* Reset */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #74ebd5 0%, #ACB6E5 100%);
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .container {
            width: 420px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 16px;
            box-shadow: 0 12px 25px rgba(0, 0, 0, 0.15);
            padding: 40px 35px;
            text-align: center;
            backdrop-filter: blur(8px);
            animation: fadeIn 0.8s ease-in-out;
        }

        h2 {
            font-size: 26px;
            color: #2c3e50;
            margin-bottom: 25px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }

        label {
            display: block;
            margin-top: 12px;
            color: #555;
            text-align: left;
            font-weight: 500;
        }

        input[type="text"],
        input[type="email"],
        input[type="password"],
        select {
            width: 100%;
            padding: 12px;
            margin-top: 6px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s ease;
        }

        input:focus,
        select:focus {
            border-color: #3498db;
            box-shadow: 0 0 6px rgba(52, 152, 219, 0.4);
            outline: none;
        }

        button {
            width: 100%;
            padding: 14px;
            margin-top: 20px;
            background: linear-gradient(135deg, #3498db, #2ecc71);
            border: none;
            color: white;
            font-size: 16px;
            font-weight: 500;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }

        button:hover {
            background: linear-gradient(135deg, #2980b9, #27ae60);
            transform: translateY(-3px);
            box-shadow: 0 6px 14px rgba(0,0,0,0.15);
        }

        .message {
            margin-top: 18px;
            font-size: 14px;
            font-weight: 500;
            color: <%= msg.startsWith("✅") ? "#27ae60" : "#e74c3c" %>;
        }

        .back-link {
            display: inline-block;
            margin-top: 20px;
            font-size: 14px;
            color: #2980b9;
            text-decoration: none;
            transition: color 0.3s;
        }

        .back-link:hover {
            color: #1b5c8c;
            text-decoration: underline;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>📝 User Registration</h2>
        <form method="post">
            <label>Full Name</label>
            <input type="text" name="name" placeholder="Enter your full name" required>

            <label>Email</label>
            <input type="email" name="email" placeholder="Enter your email" required>

            <label>Password</label>
            <input type="password" name="password" placeholder="Create a password" required>

            <label>Security Question</label>
            <select name="security_question" required>
                <option value="What is your pet's name?">What is your pet's name?</option>
                <option value="What is your favorite color?">What is your favorite color?</option>
                <option value="What city were you born in?">What city were you born in?</option>
                <option value="What is your mother's maiden name?">What is your mother's maiden name?</option>
            </select>

            <label>Your Answer</label>
            <input type="text" name="security_answer" placeholder="Enter your answer" required>

            <button type="submit">Register</button>
        </form>
        <p class="message"><%= msg %></p>
        <a href="login.jsp" class="back-link">Already have an account? Login</a>
    </div>
</body>
</html>
