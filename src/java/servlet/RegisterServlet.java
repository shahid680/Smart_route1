package servlet;

import dao.UserDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.UserModel;
import util.PasswordUtil;


@WebServlet(name = "RegisterServlet", urlPatterns = {"/RegisterServlet"})
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        UserDAO userDAO = new UserDAO();

     
        if (username == null || username.trim().isEmpty()
                || password == null || password.isEmpty()) {
            showErrorOnRegisterPage(request, response, "Please fill in all fields.");
            return;
        }
        if (!password.equals(confirmPassword)) {
            showErrorOnRegisterPage(request, response, "Passwords do not match.");
            return;
        }
        if (password.length() < 4) {
            showErrorOnRegisterPage(request, response, "Password must be at least 4 characters.");
            return;
        }
        if (userDAO.usernameExists(username.trim())) {
            showErrorOnRegisterPage(request, response, "That username is already taken.");
            return;
        }

  
        UserModel newUser = new UserModel();
        newUser.setUsername(username.trim());
        newUser.setPassword(PasswordUtil.hashPassword(password));

        boolean saved = userDAO.registerUser(newUser);

        if (saved) {
            request.setAttribute("successMessage", "Registration successful! Please log in.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } else {
            showErrorOnRegisterPage(request, response, "Something went wrong. Please try again.");
        }
    }

    private void showErrorOnRegisterPage(HttpServletRequest request, HttpServletResponse response,
                                          String message) throws ServletException, IOException {
        request.setAttribute("errorMessage", message);
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }
}
