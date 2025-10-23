/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Main.java to edit this template
 */
package basededatos;
import java.sql.*;

/**
 *
 * @author smont
 */
public class BaseDeDatos {
    public static void main(String[] args) {

        String url = "jdbc:mysql://localhost:3306/biblioteca";
        String user = "root";
        String password = "0518";

        String titulo = "Java sin auto_increment";
        // String autor = "Sergio";
        // probar validación de datos en autor
        String autor = null;
        String editorial = "Editorial Manual";
        int anioEdicion = 2025;

        try (Connection conn = DriverManager.getConnection(url, user, password)) {

            // 1. Obtener el ID máximo actual

            String consultaMaxId = "SELECT COALESCE(MAX(id), 0) + 1 AS nuevoId FROM Libro";
            int nuevoId = 0;

            try (PreparedStatement psMax = conn.prepareStatement(consultaMaxId);
                 ResultSet rs = psMax.executeQuery()) {
                if (rs.next()) {
                    nuevoId = rs.getInt("nuevoId");
                }
            }

            // 2. Validar datos antes de insertar
            if (titulo.length() > 150 || anioEdicion < 0) {
                System.out.println("Datos inválidos.");
                return;
            }

            // 3. Insertar con ID manual
            String sql = "INSERT INTO Libro (id, titulo, autor, editorial, anioEdicion, eliminado) VALUES (?, ?, ?, ?, ?, FALSE)";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, nuevoId);
                ps.setString(2, titulo);
                ps.setString(3, autor);
                ps.setString(4, editorial);
                ps.setInt(5, anioEdicion);

                int filas = ps.executeUpdate();
                System.out.println("Libro insertado con ID manual: " + nuevoId);
            }

        } catch (SQLException e) {
            System.err.println("Error al insertar libro: " + e.getMessage());
        }
    }
}