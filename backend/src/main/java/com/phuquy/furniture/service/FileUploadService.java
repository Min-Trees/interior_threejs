package com.phuquy.furniture.service;

import com.phuquy.furniture.exception.BadRequestException;
import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

@Service
@Slf4j
public class FileUploadService {

    @Value("${app.upload.dir:uploads}")
    private String baseUploadDir;

    private static final Set<String> ALLOWED_IMAGE_EXTENSIONS = Set.of(
            "jpg", "jpeg", "png", "webp", "svg", "gif"
    );

    private static final Set<String> ALLOWED_MODEL_EXTENSIONS = Set.of(
            "glb", "gltf", "bin", "usdz", "obj"
    );

    @PostConstruct
    public void init() {
        try {
            Files.createDirectories(Paths.get(baseUploadDir, "images"));
            Files.createDirectories(Paths.get(baseUploadDir, "models"));
            log.info("Initialized upload storage directories at: {}", Paths.get(baseUploadDir).toAbsolutePath());
        } catch (IOException e) {
            log.error("Could not create upload directories: {}", e.getMessage());
        }
    }

    public String uploadImage(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new BadRequestException("Tệp hình ảnh không được để trống");
        }

        if (file.getSize() > 15 * 1024 * 1024) { // 15MB
            throw new BadRequestException("Dung lượng hình ảnh vượt quá giới hạn cho phép (tối đa 15MB)");
        }

        String originalFilename = file.getOriginalFilename() != null ? file.getOriginalFilename() : "image.jpg";
        String ext = getFileExtension(originalFilename).toLowerCase();

        if (!ALLOWED_IMAGE_EXTENSIONS.contains(ext)) {
            throw new BadRequestException("Định dạng hình ảnh không hợp lệ. Chỉ chấp nhận JPG, JPEG, PNG, WEBP, SVG");
        }

        String safeName = UUID.randomUUID() + "_" + sanitizeFilename(originalFilename);
        Path targetLocation = Paths.get(baseUploadDir, "images", safeName);

        try {
            Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
            log.info("Uploaded image successfully: {}", targetLocation.toAbsolutePath());
            return "/uploads/images/" + safeName;
        } catch (IOException e) {
            log.error("Failed to store image: {}", e.getMessage());
            throw new BadRequestException("Lỗi lưu trữ hình ảnh trên máy chủ: " + e.getMessage());
        }
    }

    public String uploadModel3D(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new BadRequestException("Tệp mô hình 3D không được để trống");
        }

        if (file.getSize() > 100 * 1024 * 1024) { // 100MB
            throw new BadRequestException("Dung lượng mô hình 3D vượt quá giới hạn cho phép (tối đa 100MB)");
        }

        String originalFilename = file.getOriginalFilename() != null ? file.getOriginalFilename() : "model.glb";
        String ext = getFileExtension(originalFilename).toLowerCase();

        if (!ALLOWED_MODEL_EXTENSIONS.contains(ext)) {
            throw new BadRequestException("Định dạng mô hình 3D không hợp lệ. Chỉ chấp nhận GLB, GLTF, USDZ, BIN, OBJ");
        }

        String safeName = UUID.randomUUID() + "_" + sanitizeFilename(originalFilename);
        Path targetLocation = Paths.get(baseUploadDir, "models", safeName);

        try {
            Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
            log.info("Uploaded 3D model successfully: {}", targetLocation.toAbsolutePath());
            return "/uploads/models/" + safeName;
        } catch (IOException e) {
            log.error("Failed to store 3D model: {}", e.getMessage());
            throw new BadRequestException("Lỗi lưu trữ mô hình 3D trên máy chủ: " + e.getMessage());
        }
    }

    private String getFileExtension(String filename) {
        int dotIndex = filename.lastIndexOf('.');
        return (dotIndex == -1) ? "" : filename.substring(dotIndex + 1);
    }

    private String sanitizeFilename(String filename) {
        return filename.replaceAll("[^a-zA-Z0-9.-]", "_");
    }
}
