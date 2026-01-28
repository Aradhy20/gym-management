const path = require('path');
const fs = require('fs');
const React = require('react');

// Configure Babel to transpile JSX and ES6 imports on the fly for the template
require('@babel/register')({
    ignore: [/(node_modules)/],
    presets: ['@babel/preset-env', '@babel/preset-react']
});

// Import the component after babel registration
const GymInvoicePDF = require('../templates/GymInvoicePDF').default;
const { renderToStream, renderToBuffer } = require('@react-pdf/renderer');

class InvoicePdfService {
    /**
     * Get the upload directory path for invoice PDFs
     * @returns {string}
     */
    static getUploadDirectory() {
        return path.join(__dirname, '..', 'uploads', 'invoices');
    }

    /**
     * Ensure the upload directory exists
     */
    static ensureUploadDirectory() {
        const uploadDir = this.getUploadDirectory();
        if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
        }
    }

    /**
     * Get the file path for an invoice PDF
     * @param {number} invoiceId - The invoice ID
     * @param {string} invoiceNumber - The invoice number
     * @returns {string}
     */
    static getInvoicePdfPath(invoiceId, invoiceNumber) {
        const sanitizedNumber = invoiceNumber.replace(/[^a-zA-Z0-9-]/g, '_');
        const filename = `invoice_${invoiceId}_${sanitizedNumber}.pdf`;
        return path.join(this.getUploadDirectory(), filename);
    }

    /**
     * Generate PDF stream for an invoice
     * @param {Object} invoice - The invoice data object
     * @returns {Promise<NodeJS.ReadableStream>}
     */
    static async generateInvoicePdf(invoice) {
        try {
            const logoPath = null;

            // Render to stream
            const stream = await renderToStream(
                React.createElement(GymInvoicePDF, { invoice, logoPath })
            );

            return stream;
        } catch (error) {
            console.error('PDF Generation Error:', error);
            throw new Error('Failed to generate PDF');
        }
    }

    /**
     * Generate PDF and save to disk
     * @param {Object} invoice - The invoice data object
     * @param {number} invoiceId - The invoice ID
     * @param {string} invoiceNumber - The invoice number
     * @returns {Promise<string>} - Returns the relative path to the saved PDF
     */
    static async generateAndSaveInvoicePdf(invoice, invoiceId, invoiceNumber) {
        try {
            // Ensure directory exists
            this.ensureUploadDirectory();

            const logoPath = null;

            // Render to buffer
            const pdfBuffer = await renderToBuffer(
                React.createElement(GymInvoicePDF, { invoice, logoPath })
            );

            // Get file path
            const filePath = this.getInvoicePdfPath(invoiceId, invoiceNumber);

            // Write to disk
            fs.writeFileSync(filePath, pdfBuffer);

            // Return relative path for database storage
            const relativePath = path.relative(
                path.join(__dirname, '..'),
                filePath
            );

            return relativePath;
        } catch (error) {
            console.error('PDF Save Error:', error);
            throw new Error('Failed to save PDF');
        }
    }

    /**
     * Check if a PDF file exists
     * @param {string} pdfPath - The relative path to the PDF
     * @returns {boolean}
     */
    static pdfExists(pdfPath) {
        if (!pdfPath) return false;
        const absolutePath = path.join(__dirname, '..', pdfPath);
        return fs.existsSync(absolutePath);
    }

    /**
     * Get absolute path from relative path
     * @param {string} relativePath - The relative path stored in database
     * @returns {string}
     */
    static getAbsolutePath(relativePath) {
        return path.join(__dirname, '..', relativePath);
    }
}

module.exports = InvoicePdfService;
