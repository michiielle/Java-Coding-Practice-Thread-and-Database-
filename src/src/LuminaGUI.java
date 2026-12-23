import javax.swing.*;
import javax.swing.border.EmptyBorder;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.sql.SQLException;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class LuminaGUI extends JFrame {
    private static final int SIMULATED_DB_DELAY_MS = 0;

    private enum UiState {
        READY("Ready", new Color(0xDCFCE7), new Color(0x166534), new Color(0x86EFAC)),
        BUSY("Saving", new Color(0xFEF3C7), new Color(0x92400E), new Color(0xF59E0B)),
        ERROR("Error", new Color(0xFEE2E2), new Color(0x991B1B), new Color(0xFCA5A5));

        final String baseText;
        final Color bg;
        final Color fg;
        final Color border;

        UiState(String baseText, Color bg, Color fg, Color border) {
            this.baseText = baseText;
            this.bg = bg;
            this.fg = fg;
            this.border = border;
        }
    }

    private final LayananDAO dao = new LayananDAO();
    private final ExecutorService dbExecutor = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "lumina-db-worker");
        t.setDaemon(true);
        return t;
    });

    private final JTextField tfIdLayanan = new JTextField(15);
    private final JTextField tfNamaLayanan = new JTextField(15);
    private final JTextField tfJenisLayanan = new JTextField(15);
    private final JTextField tfDeskripsi = new JTextField(15);
    private final JComboBox<String> cbOperator = new JComboBox<>();

    private final JButton btnAdd = createActionButton("Add", new Color(0x2563EB));
    private final JButton btnUpdate = createActionButton("Update", new Color(0x0D9488));
    private final JButton btnDelete = createActionButton("Delete", new Color(0xDC2626));
    private final JButton btnRefresh = createActionButton("Refresh", new Color(0x475569));
    private final JLabel lblStatus = new JLabel("Ready");

    private final DefaultTableModel model;
    private final JTable table;

    private JButton activeBusyButton = null;
    private String activeBusyDefaultLabel = null;
    private String busyPrefix = "Saving";
    private int dotStep = 0;
    private final Timer statusPulseTimer;

    public LuminaGUI() {
        super("Lumina Studio - Manajemen Layanan (Threaded DAO)");

        JPanel inputPanel = new JPanel(new GridLayout(5, 2, 6, 6));
        inputPanel.setBorder(BorderFactory.createEmptyBorder(10, 10, 10, 10));

        inputPanel.add(new JLabel("ID Layanan (contoh: LYN009):"));
        inputPanel.add(tfIdLayanan);

        inputPanel.add(new JLabel("ID Pegawai Operator:"));
        inputPanel.add(cbOperator);

        inputPanel.add(new JLabel("Nama Layanan:"));
        inputPanel.add(tfNamaLayanan);

        inputPanel.add(new JLabel("Jenis Layanan:"));
        inputPanel.add(tfJenisLayanan);

        inputPanel.add(new JLabel("Deskripsi:"));
        inputPanel.add(tfDeskripsi);

        model = new DefaultTableModel(new String[]{
            "id_layanan", "id_operator", "nama_layanan", "jenis_layanan", "deskripsi"
        }, 0) {
            @Override
            public boolean isCellEditable(int row, int column) {
                return false;
            }
        };
        table = new JTable(model);
        JScrollPane scrollPane = new JScrollPane(table);

        table.getSelectionModel().addListSelectionListener(e -> {
            if (!e.getValueIsAdjusting()) {
                syncFormFromSelectedRow();
            }
        });

        styleStatusBadge();

        JPanel buttonPanel = new JPanel(new FlowLayout(FlowLayout.CENTER, 8, 8));
        buttonPanel.setBackground(new Color(0xF8FAFC));
        buttonPanel.setBorder(BorderFactory.createMatteBorder(1, 0, 0, 0, new Color(0xE2E8F0)));
        buttonPanel.add(btnAdd);
        buttonPanel.add(btnUpdate);
        buttonPanel.add(btnDelete);
        buttonPanel.add(btnRefresh);
        buttonPanel.add(lblStatus);

        add(inputPanel, BorderLayout.NORTH);
        add(scrollPane, BorderLayout.CENTER);
        add(buttonPanel, BorderLayout.SOUTH);

        statusPulseTimer = new Timer(260, e -> {
            dotStep = (dotStep % 3) + 1;
            String dots = ".".repeat(dotStep);
            lblStatus.setText(busyPrefix + dots);
            if (activeBusyButton != null) {
                activeBusyButton.setText(busyPrefix + dots);
            }
        });

        btnAdd.addActionListener(e -> addLayananAsync());
        btnUpdate.addActionListener(e -> updateLayananAsync());
        btnDelete.addActionListener(e -> deleteLayananAsync());
        btnRefresh.addActionListener(e -> refreshAllAsync("Refreshing", btnRefresh));

        setSize(820, 500);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);

        refreshAllAsync("Loading", btnRefresh);
        setVisible(true);
    }

    private JButton createActionButton(String text, Color accent) {
        JButton btn = new JButton(text);
        btn.putClientProperty("accentColor", accent);
        btn.setFocusPainted(false);
        btn.setFont(btn.getFont().deriveFont(Font.BOLD));
        btn.setForeground(Color.WHITE);
        btn.setBackground(accent);
        btn.setBorder(new EmptyBorder(7, 14, 7, 14));
        return btn;
    }

    private void styleStatusBadge() {
        lblStatus.setOpaque(true);
        lblStatus.setFont(lblStatus.getFont().deriveFont(Font.BOLD));
        applyStatusStyle(UiState.READY, "Ready");
    }

    private void applyStatusStyle(UiState state, String text) {
        lblStatus.setBackground(state.bg);
        lblStatus.setForeground(state.fg);
        lblStatus.setBorder(BorderFactory.createCompoundBorder(
            BorderFactory.createLineBorder(state.border, 1, true),
            new EmptyBorder(5, 12, 5, 12)
        ));
        lblStatus.setText(text);
    }

    private void setBusyState(boolean busy, String prefix, JButton triggerBtn) {
        JButton[] buttons = {btnAdd, btnUpdate, btnDelete, btnRefresh};
        if (busy) {
            activeBusyButton = triggerBtn;
            activeBusyDefaultLabel = triggerBtn != null ? triggerBtn.getText() : null;
            busyPrefix = prefix;
            dotStep = 0;

            for (JButton b : buttons) {
                b.setEnabled(false);
                if (b == triggerBtn) {
                    b.setBackground(new Color(0xF59E0B));
                    b.setForeground(new Color(0x1F2937));
                    b.setText(prefix + "…");
                } else {
                    b.setBackground(new Color(0xCBD5E1));
                    b.setForeground(new Color(0x64748B));
                }
            }
            applyStatusStyle(UiState.BUSY, prefix + "…");
            statusPulseTimer.start();
        } else {
            statusPulseTimer.stop();
            for (JButton b : buttons) {
                Color accent = (Color) b.getClientProperty("accentColor");
                b.setEnabled(true);
                b.setBackground(accent != null ? accent : UIManager.getColor("Button.background"));
                b.setForeground(Color.WHITE);
            }
            if (activeBusyButton != null && activeBusyDefaultLabel != null) {
                activeBusyButton.setText(activeBusyDefaultLabel);
            }
            activeBusyButton = null;
            activeBusyDefaultLabel = null;
        }
    }

    private void sleepQuietly(int millis) {
        if (millis <= 0) return;
        try {
            Thread.sleep(millis);
        } catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
    }

    private void syncFormFromSelectedRow() {
        int row = table.getSelectedRow();
        if (row == -1) return;
        tfIdLayanan.setText(model.getValueAt(row, 0).toString());
        cbOperator.setSelectedItem(model.getValueAt(row, 1).toString());
        tfNamaLayanan.setText(model.getValueAt(row, 2).toString());
        tfJenisLayanan.setText(model.getValueAt(row, 3).toString());
        Object descVal = model.getValueAt(row, 4);
        tfDeskripsi.setText(descVal != null ? descVal.toString() : "");
    }

    private void refreshAllAsync(String prefix, JButton triggerBtn) {
        setBusyState(true, prefix, triggerBtn);

        dbExecutor.execute(() -> {
            try {
                List<String> operators = dao.findOperatorIds();
                List<LayananDAO.LayananRecord> rows = dao.findAllLayanan();

                SwingUtilities.invokeLater(() -> {
                    String selectedOp = (String) cbOperator.getSelectedItem();
                    cbOperator.removeAllItems();
                    for (String op : operators) {
                        cbOperator.addItem(op);
                    }
                    if (selectedOp != null) {
                        cbOperator.setSelectedItem(selectedOp);
                    }

                    replaceTableRows(rows);
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.READY, "Ready");
                });
            } catch (SQLException ex) {
                SwingUtilities.invokeLater(() -> {
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.ERROR, "Error");
                    JOptionPane.showMessageDialog(this, "Database load error: " + ex.getMessage());
                });
            }
        });
    }

    private void addLayananAsync() {
        LayananDAO.LayananRecord rec = readFormOrWarn();
        if (rec == null) return;

        // 1. Click handler -> disable button -> show colored "Saving…"
        setBusyState(true, "Saving", btnAdd);

        // 2. DB on a thread
        dbExecutor.execute(() -> {
            try {
                dao.insertLayananTx(rec);
                sleepQuietly(SIMULATED_DB_DELAY_MS);
                List<LayananDAO.LayananRecord> rows = dao.findAllLayanan();

                // 3. invokeLater -> UI/GUI
                SwingUtilities.invokeLater(() -> {
                    replaceTableRows(rows);
                    clearInputs();
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.READY, "Saved");
                    JOptionPane.showMessageDialog(this, "Layanan berhasil ditambahkan!");
                });
            } catch (SQLException ex) {
                SwingUtilities.invokeLater(() -> {
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.ERROR, "Save failed");
                    JOptionPane.showMessageDialog(this, "Error adding data: " + ex.getMessage());
                });
            }
        });
    }

    private void updateLayananAsync() {
        LayananDAO.LayananRecord rec = readFormOrWarn();
        if (rec == null) return;

        setBusyState(true, "Saving", btnUpdate);

        dbExecutor.execute(() -> {
            try {
                dao.updateLayananTx(rec);
                sleepQuietly(SIMULATED_DB_DELAY_MS);
                List<LayananDAO.LayananRecord> rows = dao.findAllLayanan();

                SwingUtilities.invokeLater(() -> {
                    replaceTableRows(rows);
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.READY, "Updated");
                    JOptionPane.showMessageDialog(this, "Layanan " + rec.idLayanan + " berhasil diperbarui!");
                });
            } catch (SQLException ex) {
                SwingUtilities.invokeLater(() -> {
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.ERROR, "Update failed");
                    JOptionPane.showMessageDialog(this, "Error updating data: " + ex.getMessage());
                });
            }
        });
    }

    private void deleteLayananAsync() {
        int selectedRow = table.getSelectedRow();
        if (selectedRow == -1) {
            JOptionPane.showMessageDialog(this, "Pilih baris layanan yang ingin dihapus!");
            return;
        }
        String idLayanan = model.getValueAt(selectedRow, 0).toString();

        int confirm = JOptionPane.showConfirmDialog(
            this,
            "Hapus layanan " + idLayanan + "?",
            "Konfirmasi Hapus",
            JOptionPane.YES_NO_OPTION
        );
        if (confirm != JOptionPane.YES_OPTION) {
            return;
        }

        setBusyState(true, "Deleting", btnDelete);

        dbExecutor.execute(() -> {
            try {
                dao.deleteLayananTx(idLayanan);
                sleepQuietly(SIMULATED_DB_DELAY_MS);
                List<LayananDAO.LayananRecord> rows = dao.findAllLayanan();

                SwingUtilities.invokeLater(() -> {
                    replaceTableRows(rows);
                    clearInputs();
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.READY, "Deleted");
                    JOptionPane.showMessageDialog(this, "Layanan " + idLayanan + " berhasil dihapus!");
                });
            } catch (SQLException ex) {
                SwingUtilities.invokeLater(() -> {
                    setBusyState(false, "", null);
                    applyStatusStyle(UiState.ERROR, "Delete failed");
                    JOptionPane.showMessageDialog(this, "Error deleting data: " + ex.getMessage());
                });
            }
        });
    }

    private LayananDAO.LayananRecord readFormOrWarn() {
        String id = tfIdLayanan.getText().trim();
        String op = (String) cbOperator.getSelectedItem();
        String nama = tfNamaLayanan.getText().trim();
        String jenis = tfJenisLayanan.getText().trim();
        String deskripsi = tfDeskripsi.getText().trim();

        if (id.isEmpty() || op == null || nama.isEmpty() || jenis.isEmpty()) {
            JOptionPane.showMessageDialog(this, "Harap isi ID Layanan, Operator, Nama, dan Jenis Layanan!");
            return null;
        }
        return new LayananDAO.LayananRecord(id, op, nama, jenis, deskripsi);
    }

    private void replaceTableRows(List<LayananDAO.LayananRecord> rows) {
        model.setRowCount(0);
        for (LayananDAO.LayananRecord r : rows) {
            model.addRow(new Object[]{r.idLayanan, r.idOperator, r.namaLayanan, r.jenisLayanan, r.deskripsi});
        }
    }

    private void clearInputs() {
        tfIdLayanan.setText("");
        tfNamaLayanan.setText("");
        tfJenisLayanan.setText("");
        tfDeskripsi.setText("");
    }

    @Override
    public void dispose() {
        statusPulseTimer.stop();
        dbExecutor.shutdownNow();
        super.dispose();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try {
                UIManager.setLookAndFeel(UIManager.getCrossPlatformLookAndFeelClassName());
            } catch (Exception ignored) {
            }
            new LuminaGUI();
        });
    }
}
