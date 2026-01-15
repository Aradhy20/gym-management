import React from "react";
import {
    Document,
    Page,
    Text,
    View,
    StyleSheet,
    Image,
    Svg,
    Path,
} from "@react-pdf/renderer";
import path from 'path';

// Define styles
const styles = StyleSheet.create({
    page: {
        fontFamily: "Helvetica",
        paddingBottom: 60, // Space for footer
        backgroundColor: "#ffffff",
        position: "relative",
    },
    // Header styles refactored for reliability
    headerContent: {
        position: "absolute",
        top: 0,
        left: 0,
        width: "100%",
        flexDirection: "row",
        justifyContent: "space-between",
        paddingTop: 30,
        paddingHorizontal: 40,
        color: "#ffffff",
    },
    companyDetails: {
        flexDirection: "column",
        width: "50%",
    },
    companyLogo: {
        height: 40,
        width: 150,
        objectFit: "contain",
        marginBottom: 10,
    },
    companyName: {
        fontSize: 18,
        fontWeight: "bold",
        textTransform: "uppercase",
    },
    tagline: {
        fontSize: 10,
        marginTop: 4,
        opacity: 0.8,
    },
    invoiceTitleBlock: {
        alignItems: "flex-end",
    },
    invoiceTitle: {
        fontSize: 32,
        fontWeight: "bold",
        color: "#bf9b30",
        textTransform: "uppercase",
        marginBottom: 15,
    },
    metaTable: {
        alignItems: "flex-end",
    },
    metaRow: {
        flexDirection: "row",
        justifyContent: "flex-end",
        marginBottom: 4,
    },
    metaLabel: {
        fontSize: 10,
        color: "#ffffff",
        marginRight: 10,
        minWidth: 50,
    },
    metaValue: {
        fontSize: 10,
        color: "#ffffff",
        fontWeight: "bold",
        textAlign: "right",
        minWidth: 70,
    },
    body: {
        padding: "20px 40px",
        marginTop: 180, // Offset for absolute header
    },
    clientSection: {
        flexDirection: "row",
        justifyContent: "space-between",
        marginBottom: 20,
    },
    column: {
        width: "45%",
    },
    sectionTitle: {
        fontSize: 12,
        fontWeight: "bold",
        color: "#333333",
        marginBottom: 8,
    },
    infoText: {
        fontSize: 10,
        color: "#555555",
        marginBottom: 3,
        lineHeight: 1.4,
    },
    infoTextName: {
        fontSize: 12,
        fontWeight: "bold",
        color: "#333333",
        marginBottom: 3,
    },
    table: {
        width: "100%",
        marginTop: 20,
    },
    tableHeader: {
        flexDirection: "row",
        backgroundColor: "#bf9b30",
        padding: 8,
        alignItems: "center",
    },
    th: {
        fontSize: 10,
        color: "#ffffff",
        fontWeight: "bold",
    },
    tableRow: {
        flexDirection: "row",
        borderBottomWidth: 1,
        borderBottomColor: "#eeeeee",
        padding: 8,
        alignItems: "center",
    },
    tableRowEven: {
        backgroundColor: "#f9f9f9",
    },
    td: {
        fontSize: 10,
        color: "#333333",
    },
    // Column Widths
    col1: { width: "10%" },
    col2: { width: "40%" },
    col3: { width: "15%" },
    col4: { width: "15%", textAlign: "center" },
    col5: { width: "20%", textAlign: "right" },

    summaryContainer: {
        flexDirection: "row",
        justifyContent: "flex-end",
        marginTop: 10,
    },
    summaryTable: {
        width: 250,
    },
    summaryRow: {
        flexDirection: "row",
        justifyContent: "space-between",
        paddingVertical: 5,
        borderBottomWidth: 1,
        borderBottomColor: "#eeeeee",
    },
    summaryLabel: {
        fontSize: 10,
        color: "#555555",
    },
    summaryValue: {
        fontSize: 10,
        color: "#333333",
        fontWeight: "bold",
        textAlign: "right",
    },
    totalRow: {
        backgroundColor: "#022b3a",
        padding: 8,
        flexDirection: "row",
        justifyContent: "space-between",
        marginTop: 5,
    },
    totalLabel: {
        fontSize: 12,
        color: "#ffffff",
        fontWeight: "bold",
    },
    totalValue: {
        fontSize: 12,
        color: "#ffffff",
        fontWeight: "bold",
        textAlign: "right",
    },
    footerContent: {
        flexDirection: "row",
        justifyContent: "space-between",
        alignItems: "flex-end",
        padding: "0 40px",
        marginTop: "auto",
        marginBottom: 100, // Push up from colored footer
    },
    terms: {
        width: "60%",
    },
    signature: {
        width: "30%",
        borderTopWidth: 1,
        borderTopColor: "#cccccc",
        paddingTop: 5,
        alignItems: "center",
    },
    signatureText: {
        fontSize: 11,
        fontWeight: "bold",
        color: "#555555",
    },
    footerBg: {
        position: "absolute",
        bottom: 0,
        left: 0,
        right: 0,
        height: 80,
        // Svg used for shape
    },
    thankYouText: {
        position: "absolute",
        bottom: 20,
        width: "100%",
        textAlign: "center",
        color: "#ffffff",
        fontSize: 10,
        zIndex: 20,
    },
});

const GymInvoicePDF = ({ invoice, logoPath }) => {
    if (!invoice) return null;

    const formatDate = (date) => {
        return new Date(date).toLocaleDateString("en-IN", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
        });
    };

    const formatCurrency = (amount) => {
        return (
            "Rs. " +
            new Intl.NumberFormat("en-IN", {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2,
            }).format(amount)
        );
    };

    return (
        <Document>
            <Page size="A4" style={styles.page}>
                {/* Top Wave Background SVG */}
                <View
                    style={{
                        position: "absolute",
                        top: 0,
                        left: 0,
                        width: "100%",
                        height: 150,
                        backgroundColor: "#022b3a",
                        zIndex: -1,
                    }}
                >
                    <Svg
                        viewBox="0 0 500 20"
                        width="100%"
                        height="20"
                        style={{ position: "absolute", bottom: -1 }}
                        preserveAspectRatio="none"
                    >
                        <Path d="M0,0 Q250,20 500,0 L500,20 L0,20 Z" fill="#ffffff" />
                    </Svg>
                    <Svg
                        viewBox="0 0 500 10"
                        width="100%"
                        height="20"
                        style={{ position: "absolute", bottom: -5 }}
                        preserveAspectRatio="none"
                    >
                        <Path
                            d="M0,0 Q250,20 500,0"
                            stroke="#bf9b30"
                            strokeWidth="3"
                            fill="none"
                        />
                    </Svg>
                </View>

                {/* HEADER */}
                <View style={styles.headerContent}>
                    <View style={styles.companyDetails}>
                        {/* Use passed logoPath or fallback */}
                        {logoPath ? <Image style={styles.companyLogo} src={logoPath} /> : null}
                        <Text style={styles.companyName}>{invoice.branch.name}</Text>
                        <Text style={styles.tagline}>Tagline Goes Here</Text>
                    </View>
                    <View style={styles.invoiceTitleBlock}>
                        <Text style={styles.invoiceTitle}>GYM INVOICE</Text>
                        <View style={styles.metaTable}>
                            <View style={styles.metaRow}>
                                <Text style={styles.metaLabel}>Invoice :</Text>
                                <Text style={styles.metaValue}>#{invoice.invoiceNumber}</Text>
                            </View>
                            <View style={styles.metaRow}>
                                <Text style={styles.metaLabel}>Date :</Text>
                                <Text style={styles.metaValue}>
                                    {formatDate(invoice.generatedAt)}
                                </Text>
                            </View>
                            <View style={styles.metaRow}>
                                <Text style={styles.metaLabel}>Total Due :</Text>
                                <Text style={styles.metaValue}>
                                    {formatCurrency(invoice.amounts.totalAmount)}
                                </Text>
                            </View>
                        </View>
                    </View>
                </View>

                {/* BODY */}
                <View style={styles.body}>
                    <View style={styles.clientSection}>
                        {/* Payment Info */}
                        <View style={styles.column}>
                            <Text style={styles.sectionTitle}>Payment Info:</Text>
                            <Text style={styles.infoText}>Account No: 000 000 000 000</Text>
                            <Text style={styles.infoText}>
                                A/C Name: {invoice.branch.name}
                            </Text>
                            <Text style={styles.infoText}>
                                Branch Details: {invoice.branch.address}
                            </Text>
                        </View>

                        {/* Invoice To */}
                        <View style={styles.column}>
                            <Text style={styles.sectionTitle}>Invoice To:</Text>
                            <Text style={styles.infoTextName}>{invoice.member.name}</Text>
                            {invoice.member.address && (
                                <Text style={styles.infoText}>{invoice.member.address}</Text>
                            )}
                            <Text style={styles.infoText}>{invoice.member.phone}</Text>
                            <Text style={styles.infoText}>{invoice.member.email}</Text>
                        </View>
                    </View>

                    {/* Table */}
                    <View style={styles.table}>
                        <View style={styles.tableHeader}>
                            <Text style={[styles.th, styles.col1]}>SL.</Text>
                            <Text style={[styles.th, styles.col2]}>Product Description</Text>
                            <Text style={[styles.th, styles.col3]}>Price</Text>
                            <Text style={[styles.th, styles.col4]}>Qty/Days</Text>
                            <Text style={[styles.th, styles.col5]}>Total</Text>
                        </View>
                        <View style={styles.tableRow}>
                            <Text style={[styles.td, styles.col1]}>01.</Text>
                            <View style={[styles.col2]}>
                                <Text style={[styles.td, { fontWeight: "bold" }]}>
                                    {invoice.package.name}
                                </Text>
                                <Text style={{ fontSize: 8, color: "#777", marginTop: 2 }}>
                                    {formatDate(invoice.subscription.startDate)} -{" "}
                                    {formatDate(invoice.subscription.endDate)}
                                </Text>
                            </View>
                            <Text style={[styles.td, styles.col3]}>
                                {formatCurrency(invoice.package.basePrice)}
                            </Text>
                            <Text style={[styles.td, styles.col4]}>
                                {invoice.package.durationDays}
                            </Text>
                            <Text style={[styles.td, styles.col5]}>
                                {formatCurrency(invoice.amounts.subtotal)}
                            </Text>
                        </View>
                    </View>

                    {/* Summary */}
                    <View style={styles.summaryContainer}>
                        <View style={styles.summaryTable}>
                            <View style={styles.summaryRow}>
                                <Text style={styles.summaryLabel}>Sub Total :</Text>
                                <Text style={styles.summaryValue}>
                                    {formatCurrency(invoice.amounts.subtotal)}
                                </Text>
                            </View>
                            {invoice.amounts.taxes && invoice.amounts.taxes.length > 0 ? (
                                invoice.amounts.taxes.map((tax, index) => (
                                    <View style={styles.summaryRow} key={index}>
                                        <Text style={styles.summaryLabel}>
                                            {tax.type || "Tax"} ({tax.percentage}%) :
                                        </Text>
                                        <Text style={styles.summaryValue}>
                                            {formatCurrency(tax.amount)}
                                        </Text>
                                    </View>
                                ))
                            ) : (
                                <View style={styles.summaryRow}>
                                    <Text style={styles.summaryLabel}>Tax :</Text>
                                    <Text style={styles.summaryValue}>
                                        {formatCurrency(invoice.amounts.taxAmount)}
                                    </Text>
                                </View>
                            )}
                            <View style={styles.summaryRow}>
                                <Text style={styles.summaryLabel}>Discount :</Text>
                                <Text style={styles.summaryValue}>
                                    {formatCurrency(invoice.amounts.discountAmount)}
                                </Text>
                            </View>
                            <View style={styles.totalRow}>
                                <Text style={styles.totalLabel}>Total :</Text>
                                <Text style={styles.totalValue}>
                                    {formatCurrency(invoice.amounts.totalAmount)}
                                </Text>
                            </View>
                        </View>
                    </View>
                </View>

                {/* Footer Content */}
                <View style={styles.footerContent}>
                    <View style={styles.terms}>
                        <Text style={styles.sectionTitle}>Terms & Conditions</Text>
                        <Text style={[styles.infoText, { fontSize: 8 }]}>
                            Lorem ipsum is simply dummy text of the printing and typesetting
                            industry. Lorem Ipsum has been the industry's.
                        </Text>
                    </View>
                    <View style={styles.signature}>
                        <Text style={styles.signatureText}>Signature</Text>
                    </View>
                </View>

                {/* Footer Background */}
                <View
                    style={{
                        position: "absolute",
                        bottom: 0,
                        left: 0,
                        width: "100%",
                        height: 80,
                        zIndex: -1,
                    }}
                >
                    <Svg
                        viewBox="0 0 500 80"
                        width="100%"
                        height="100%"
                        preserveAspectRatio="none"
                    >
                        <Path d="M0,80 L500,80 L500,30 Q250,0 0,30 Z" fill="#022b3a" />
                    </Svg>
                </View>
                <Text style={styles.thankYouText}>Thank you for your business!</Text>
            </Page>
        </Document>
    );
};

export default GymInvoicePDF;
