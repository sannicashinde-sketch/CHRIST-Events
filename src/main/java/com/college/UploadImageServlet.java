
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@WebServlet("/uploads/*")
public class UploadImageServlet extends HttpServlet {

    private static final Path UPLOAD_DIRECTORY =
            Paths.get("C:\\CampusDriveUploads").toAbsolutePath().normalize();

    @Override
    public void init() throws ServletException {
        try {
           Files.createDirectories(UPLOAD_DIRECTORY);
Files.createDirectories(UPLOAD_DIRECTORY.resolve("profiles"));
Files.createDirectories(UPLOAD_DIRECTORY.resolve("covers"));
Files.createDirectories(UPLOAD_DIRECTORY.resolve("posts"));
Files.createDirectories(UPLOAD_DIRECTORY.resolve("chat")); } catch (IOException e) {
            throw new ServletException(
                    "Unable to create Campus Drive upload directories.", e);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String requestedPath = request.getPathInfo();

        if (requestedPath == null || requestedPath.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Remove the first slash from the URL path.
        String relativePath = requestedPath.substring(1);

        // Reject empty paths and unsafe path characters.
        if (relativePath.isBlank() ||
                relativePath.contains("\\") ||
                relativePath.contains("\0")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path imagePath;

        try {
            imagePath = UPLOAD_DIRECTORY.resolve(relativePath)
                    .normalize();
        } catch (RuntimeException e) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Ensure the requested file remains inside the upload directory.
        if (!imagePath.startsWith(UPLOAD_DIRECTORY) ||
                !Files.isRegularFile(imagePath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String fileName = imagePath.getFileName()
                .toString().toLowerCase();

        // Only allow image formats used by Campus Drive.
        String contentType;

        if (fileName.endsWith(".jpg") ||
                fileName.endsWith(".jpeg")) {
            contentType = "image/jpeg";
        } else if (fileName.endsWith(".png")) {
            contentType = "image/png";
        } else if (fileName.endsWith(".gif")) {
            contentType = "image/gif";
        } else if (fileName.endsWith(".webp")) {
            contentType = "image/webp";
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        response.setContentType(contentType);
        response.setContentLengthLong(Files.size(imagePath));
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Cache-Control", "private, max-age=3600");

        try (InputStream input = Files.newInputStream(imagePath)) {
            input.transferTo(response.getOutputStream());
        }
    }
}
