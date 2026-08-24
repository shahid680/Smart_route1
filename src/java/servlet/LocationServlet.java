package servlet;

import dao.LocationDAO;
import java.io.IOException;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.LocationModel;
import util.EscapeUtil;


@WebServlet(name = "LocationServlet", urlPatterns = {"/LocationServlet"})
public class LocationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

      
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        int userId = (Integer) session.getAttribute("userId");

     
        String sourceAddress = request.getParameter("sourceAddress");
        String destAddress = request.getParameter("destAddress");
        String sourceLatStr = request.getParameter("sourceLat");
        String sourceLngStr = request.getParameter("sourceLng");
        String avgSpeedStr = request.getParameter("avgSpeed");

   
        if (sourceAddress == null || sourceAddress.trim().isEmpty()
                || destAddress == null || destAddress.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Please enter both a source and a destination.");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        double sourceLat = parseDoubleSafely(sourceLatStr, 0.0);
        double sourceLng = parseDoubleSafely(sourceLngStr, 0.0);
        double avgSpeed = parseDoubleSafely(avgSpeedStr, 40.0);

       
        if (avgSpeed <= 0) {
            avgSpeed = 40.0;
        }

     
        LocationModel loc = new LocationModel(sourceAddress.trim(), destAddress.trim(),
                sourceLat, sourceLng, avgSpeed);
        loc.setUserId(userId);

        LocationDAO dao = new LocationDAO();
        dao.insertLocation(loc);

        
        request.setAttribute("sourceAddressHtml", EscapeUtil.escapeHtml(loc.getSourceAddress()));
        request.setAttribute("destAddressHtml", EscapeUtil.escapeHtml(loc.getDestAddress()));
        request.setAttribute("sourceAddressJs", EscapeUtil.escapeJs(loc.getSourceAddress()));
        request.setAttribute("destAddressJs", EscapeUtil.escapeJs(loc.getDestAddress()));
        request.setAttribute("avgSpeed", (int) avgSpeed);

        RequestDispatcher dispatcher = request.getRequestDispatcher("result.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
       
        response.sendRedirect("index.jsp");
    }

  
    private double parseDoubleSafely(String text, double defaultValue) {
        if (text == null || text.trim().isEmpty()) {
            return defaultValue;
        }
        try {
            return Double.parseDouble(text.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
