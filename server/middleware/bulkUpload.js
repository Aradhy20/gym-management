const multer = require('multer');
const path = require('path');

// Use Memory Storage to access file buffer directly in controller
const storage = multer.memoryStorage();

const fileFilter = (req, file, cb) => {
    // Allowed extensions
    const allowedExtensions = /csv|xlsx|xls/;
    const extname = allowedExtensions.test(path.extname(file.originalname).toLowerCase());

    if (extname) {
        cb(null, true);
    } else {
        cb(new Error('Only CSV and Excel files are allowed'));
    }
};

const bulkUploadMiddleware = multer({
    storage,
    fileFilter,
    limits: {
        fileSize: 10 * 1024 * 1024, // 10MB limit
    },
});

module.exports = bulkUploadMiddleware;
