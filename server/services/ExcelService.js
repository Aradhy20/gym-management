const ExcelJS = require('exceljs');

class ExcelService {
    /**
     * Create a new workbook with standard properties
     * @param {string} creator - Name of the creator
     * @returns {ExcelJS.Workbook}
     */
    static createWorkbook(creator = 'Gym Management System') {
        const workbook = new ExcelJS.Workbook();
        workbook.creator = creator;
        workbook.lastModifiedBy = creator;
        workbook.created = new Date();
        workbook.modified = new Date();
        return workbook;
    }

    /**
     * Add a header section with title and metadata
     * @param {ExcelJS.Worksheet} worksheet 
     * @param {string} title 
     * @param {Object} metadata - Key-value pairs for top section
     * @param {number} totalColumns - Number of columns to span the title across (default 8)
     */
    static addHeader(worksheet, title, metadata = {}, totalColumns = 8) {
        // Title Row - Dynamic Merge
        worksheet.mergeCells(1, 1, 1, totalColumns);

        const titleCell = worksheet.getCell('A1');
        titleCell.value = title.toUpperCase();
        titleCell.font = { name: 'Arial', size: 16, bold: true, color: { argb: 'FFFFFFFF' } };
        titleCell.fill = {
            type: 'pattern',
            pattern: 'solid',
            fgColor: { argb: 'FF0D9488' } // Teal-600 to match theme
        };
        titleCell.alignment = { vertical: 'middle', horizontal: 'center' };
        worksheet.getRow(1).height = 30;

        // Metadata Section
        let currentRow = 2;

        // Add "Generated At" if not present
        if (!metadata['Generated At']) {
            metadata['Generated At'] = new Date().toLocaleString();
        }

        Object.entries(metadata).forEach(([key, value]) => {
            const labelCell = worksheet.getCell(`A${currentRow}`);
            const valueCell = worksheet.getCell(`B${currentRow}`);

            labelCell.value = key + ':';
            labelCell.font = { bold: true, color: { argb: 'FF555555' } };

            valueCell.value = value;
            valueCell.alignment = { horizontal: 'left' };

            currentRow++;
        });

        // Add a buffer row
        currentRow++;
        return currentRow;
    }

    /**
     * Format the data table (headers, zebra striping, borders)
     * @param {ExcelJS.Worksheet} worksheet 
     * @param {number} startRow - Row number where data table starts
     * @param {Array} columns - Column definitions
     */
    static formatSheet(worksheet, startRow, columns) {
        // Set Columns to Worksheet (offsetting startRow if needed, but usually we just set values)
        // ExcelJS columns property affects the whole sheet, which might conflict with metadata.
        // Instead, we will write the header row manually at startRow.

        const headerRow = worksheet.getRow(startRow);

        columns.forEach((col, index) => {
            const cell = headerRow.getCell(index + 1);
            cell.value = col.header;
            cell.font = { bold: true, color: { argb: 'FFFFFFFF' } };
            cell.fill = {
                type: 'pattern',
                pattern: 'solid',
                fgColor: { argb: 'FF374151' } // Gray-700
            };
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
            cell.border = {
                top: { style: 'thin' },
                left: { style: 'thin' },
                bottom: { style: 'thin' },
                right: { style: 'thin' }
            };

            // Set width
            worksheet.getColumn(index + 1).width = col.width || 20;
        });
        headerRow.height = 20;

        // AutoFilter
        worksheet.autoFilter = {
            from: { row: startRow, column: 1 },
            to: { row: startRow, column: columns.length }
        };

        // Freeze panes
        worksheet.views = [
            { state: 'frozen', xSplit: 0, ySplit: startRow }
        ];

        return startRow + 1;
    }

    /**
     * Apply style to a data row
     * @param {ExcelJS.Row} row 
     * @param {boolean} isEven 
     */
    static styleDataRow(row, isEven) {
        row.eachCell({ includeEmpty: true }, (cell) => {
            cell.border = {
                top: { style: 'thin', color: { argb: 'FFE5E7EB' } },
                left: { style: 'thin', color: { argb: 'FFE5E7EB' } },
                bottom: { style: 'thin', color: { argb: 'FFE5E7EB' } }, // Gray-200
                right: { style: 'thin', color: { argb: 'FFE5E7EB' } }
            };

            if (isEven) {
                cell.fill = {
                    type: 'pattern',
                    pattern: 'solid',
                    fgColor: { argb: 'FFF9FAFB' } // Gray-50
                };
            }
        });
    }
}

module.exports = ExcelService;
