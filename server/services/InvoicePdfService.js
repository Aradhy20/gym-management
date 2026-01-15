const path = require('path');
const React = require('react');

// Configure Babel to transpile JSX and ES6 imports on the fly for the template
require('@babel/register')({
    ignore: [/(node_modules)/],
    presets: ['@babel/preset-env', '@babel/preset-react']
});

// Import the component after babel registration
const GymInvoicePDF = require('../templates/GymInvoicePDF').default;
const { renderToStream } = require('@react-pdf/renderer');

class InvoicePdfService {
    /**
     * Generate PDF stream for an invoice
     * @param {Object} invoice - The invoice data object
     * @returns {Promise<NodeJS.ReadableStream>}
     */
    static async generateInvoicePdf(invoice) {
        try {
            // Determine logo path
            // Assuming the logo is in public/assets/images or similar
            // Adjust based on actual project structure.
            // In frontend it was: window.location.origin + "/assets/images/logo-dark.png"
            // Start with a fallback or absolute path on server if possible.
            // If the server serves static files from 'public' or 'client/dist', point there.
            // For now, let's assume we can pass null and the template handles it, 
            // OR simpler: pass a null logoPath and let the template skip rendering if missing, 
            // or point to a local file if we can find one.
            // I'll leave logoPath null for now to avoid broken image errors if file missing.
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
}

module.exports = InvoicePdfService;
