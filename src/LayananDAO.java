import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LayananDAO {
    private static final String URL = "jdbc:mysql://localhost:3306/lumina";
    private static final String USER = "root";
    private static final String PASS = "";

    public static class LayananRecord {
        public final String idLayanan;
        public final String idOperator;
        public final String namaLayanan;
        public final String jenisLayanan;
        public final String deskripsi;

        public LayananRecord(String idLayanan, String idOperator, String namaLayanan,
                             String jenisLayanan, String deskripsi) {
            this.idLayanan = idLayanan;
            this.idOperator = idOperator;
            this.namaLayanan = namaLayanan;
            this.jenisLayanan = jenisLayanan;
            this.deskripsi = deskripsi;
        }
    }

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    // READ operators (sesuai lumina.sql: tabel Operator, kolom id_operator)
    public List<String> findOperatorIds() throws SQLException {
        String sql = "SELECT id_operator FROM Operator ORDER BY id_operator";
        List<String> ids = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ids.add(rs.getString("id_operator"));
            }
        }
        return ids;
    }

    // READ layanan
    public List<LayananRecord> findAllLayanan() throws SQLException {
        String sql = "SELECT id_layanan, id_operator, nama_layanan, jenis_layanan, deskripsi " +
                     "FROM Layanan ORDER BY id_layanan";
        List<LayananRecord> rows = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String desc = rs.getString("deskripsi");
                rows.add(new LayananRecord(
                    rs.getString("id_layanan"),
                    rs.getString("id_operator"),
                    rs.getString("nama_layanan"),
                    rs.getString("jenis_layanan"),
                    desc != null ? desc : ""
                ));
            }
        }
        return rows;
    }

    // CREATE inside an explicit transaction (verifies operator exists, then inserts)
    public void insertLayananTx(LayananRecord rec) throws SQLException {
        String checkOperatorSql = "SELECT 1 FROM Operator WHERE id_operator = ?";
        String insertSql = "INSERT INTO Layanan (id_layanan, id_operator, nama_layanan, jenis_layanan, deskripsi) " +
                           "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement checkPs = conn.prepareStatement(checkOperatorSql)) {
                    checkPs.setString(1, rec.idOperator);
                    try (ResultSet rs = checkPs.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Operator tidak ditemukan: " + rec.idOperator);
                        }
                    }
                }

                try (PreparedStatement insertPs = conn.prepareStatement(insertSql)) {
                    insertPs.setString(1, rec.idLayanan);
                    insertPs.setString(2, rec.idOperator);
                    insertPs.setString(3, rec.namaLayanan);
                    insertPs.setString(4, rec.jenisLayanan);
                    insertPs.setString(5, rec.deskripsi.isEmpty() ? null : rec.deskripsi);
                    insertPs.executeUpdate();
                }

                conn.commit();
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // UPDATE inside a transaction
    public void updateLayananTx(LayananRecord rec) throws SQLException {
        String sql = "UPDATE Layanan SET id_operator = ?, nama_layanan = ?, jenis_layanan = ?, deskripsi = ? " +
                     "WHERE id_layanan = ?";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, rec.idOperator);
                ps.setString(2, rec.namaLayanan);
                ps.setString(3, rec.jenisLayanan);
                ps.setString(4, rec.deskripsi.isEmpty() ? null : rec.deskripsi);
                ps.setString(5, rec.idLayanan);
                int updated = ps.executeUpdate();
                if (updated == 0) {
                    throw new SQLException("Data tidak ditemukan untuk id_layanan: " + rec.idLayanan);
                }
                conn.commit();
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // DELETE inside a transaction
    public void deleteLayananTx(String idLayanan) throws SQLException {
        String sql = "DELETE FROM Layanan WHERE id_layanan = ?";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, idLayanan);
                int deleted = ps.executeUpdate();
                if (deleted == 0) {
                    throw new SQLException("Data tidak ditemukan untuk id_layanan: " + idLayanan);
                }
                conn.commit();
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}
