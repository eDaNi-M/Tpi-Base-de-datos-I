package basededatosdeadlock;
import java.sql.*;

public class BaseDeDatosDeadlock {

    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/biblioteca?useSSL=false&serverTimezone=UTC";
        
        String user = "root";
        String password = "0518";

        int maxRetries = 3;
        int intento = 0;
        boolean exito = false;

        while (intento < maxRetries && !exito) {
            intento++;
            try (Connection conn = DriverManager.getConnection(url, user, password)) {
                conn.setAutoCommit(false);

                // Simulación de operación crítica
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE Libro SET titulo = ? WHERE id = ?")) {
                    ps.setString(1, "Título actualizado con retry");
                    ps.setInt(2, 201); // ID bloqueado en otra sesión

                    ps.executeUpdate();
                    conn.commit();
                    System.out.println("Actualización exitosa en intento " + intento);
                    exito = true;

                } catch (SQLException e) {
                    conn.rollback();
                    if ("40001".equals(e.getSQLState()) || e.getMessage().contains("Deadlock found")) {
                        System.err.println("Deadlock detectado en intento " + intento + ". Reintentando...");
                        try { Thread.sleep(1000); } catch (InterruptedException ignored) {}
                    } else {
                        throw e; // Otro error: no reintentar
                    }
                }

            } catch (SQLException e) {
                System.err.println("Error inesperado: " + e.getMessage());
                break;
            }
        }

        if (!exito) {
            System.err.println("No se pudo completar la operación tras " + maxRetries + " intentos.");
        }
    }

}