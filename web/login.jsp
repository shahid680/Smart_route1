<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Route Finder - Login</title>
    <style>
        body { font-family: Arial, sans-serif; background:#f2f2f2; margin:0; padding:60px 20px; }
        .box { max-width:380px; margin:auto; background:#fff; padding:25px 30px; border-radius:8px;
               box-shadow: 0 2px 8px rgba(0,0,0,0.15); }
        h2 { text-align:center; color:#333; }
        label { display:block; margin-top:15px; font-weight:bold; color:#444; }
        input[type=text], input[type=password] {
            width:100%; padding:8px; margin-top:5px; box-sizing:border-box;
            border:1px solid #ccc; border-radius:4px;
        }
        button { margin-top:20px; width:100%; padding:10px; border:none; border-radius:4px;
                 background:#2b6cb0; color:#fff; font-size:16px; cursor:pointer; }
        button:hover { background:#1e4e8c; }
        .error { background:#fed7d7; color:#822727; padding:10px; border-radius:4px; margin-top:15px; font-size:13px; }
        .success { background:#c6f6d5; color:#22543d; padding:10px; border-radius:4px; margin-top:15px; font-size:13px; }
        .switchLink { text-align:center; margin-top:15px; font-size:13px; }
    </style>
</head>
<body>
<div class="box">
    <h2>Login</h2>

    <%-- Show a message if RegisterServlet or LoginServlet sent us here with one --%>
    <%
        String errorMessage = (String) request.getAttribute("errorMessage");
        String successMessage = (String) request.getAttribute("successMessage");
        if (errorMessage != null) {
    %>
        <div class="error"><%= errorMessage %></div>
    <%
        }
        if (successMessage != null) {
    %>
        <div class="success"><%= successMessage %></div>
    <%
        }
    %>

    <form action="LoginServlet" method="post">
        <label>Username</label>
        <input type="text" name="username" required autofocus>

        <label>Password</label>
        <input type="password" name="password" required>

        <button type="submit">Login</button>
    </form>

    <p class="switchLink">Don't have an account? <a href="register.jsp">Register here</a></p>
</div>
</body>
</html>
