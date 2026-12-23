import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DBConnectTest {

    public static void main(String[] args) {

        // Konfigurasi database MySQL
        String url = "jdbc:mysql://localhost:3306/lumina";
        String user = "root";
        String pass = "";

        // Proses koneksi database
        try {
            // Memuat MySQL JDBC Driver
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Membuat koneksi ke database
            Connection conn = DriverManager.getConnection(
                url, user, pass
            );

            System.out.println("================================");
            System.out.println(" CONNECTED TO MYSQL DATABASE ");
            System.out.println("================================");
            System.out.println("Status  : Connection Successful!");

            // Membuat statement
            Statement stmt = conn.createStatement();

            // Mengambil daftar tabel dalam database
            String query = "SHOW TABLES";

            ResultSet rs = stmt.executeQuery(query);

            System.out.println("\nDaftar Tabel dalam Database:");

            // Menampilkan hasil query
            while (rs.next()) {
                System.out.println("- " + rs.getString(1));
            }

        } catch (ClassNotFoundException e) {
            System.out.println("MySQL JDBC Driver tidak ditemukan!");
            e.printStackTrace();

        } catch (SQLException e) {
            System.out.println("Gagal menghubungkan ke database!");
            e.printStackTrace();
        }
    }
}
