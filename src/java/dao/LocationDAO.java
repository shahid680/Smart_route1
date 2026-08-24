package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.LocationModel;


public class LocationDAO {

   
    public boolean insertLocation(LocationModel loc) {
        String sql = "INSERT INTO location_search "
                + "(user_id, source_address, dest_address, source_lat, source_lng, avg_speed) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, loc.getUserId());
            ps.setString(2, loc.getSourceAddress());
            ps.setString(3, loc.getDestAddress());
            ps.setDouble(4, loc.getSourceLat());
            ps.setDouble(5, loc.getSourceLng());
            ps.setDouble(6, loc.getAvgSpeed());

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

   
    public List<LocationModel> getRecentSearches(int userId) {
        List<LocationModel> list = new ArrayList<>();
        String sql = "SELECT * FROM location_search WHERE user_id = ? ORDER BY id DESC LIMIT 5";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LocationModel loc = new LocationModel();
                    loc.setId(rs.getInt("id"));
                    loc.setUserId(rs.getInt("user_id"));
                    loc.setSourceAddress(rs.getString("source_address"));
                    loc.setDestAddress(rs.getString("dest_address"));
                    loc.setSourceLat(rs.getDouble("source_lat"));
                    loc.setSourceLng(rs.getDouble("source_lng"));
                    loc.setAvgSpeed(rs.getDouble("avg_speed"));
                    loc.setSearchTime(rs.getString("search_time"));
                    list.add(loc);
                }
            }

        } catch (SQLException e) {
            
            e.printStackTrace();
        }
        return list;
    }
}
