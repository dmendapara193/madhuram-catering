<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ReviewOrder.aspx.cs" Inherits="MadhuramCatering.Customer.ReviewOrder" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Review Your Order</title>
    <link href="../Styles/style.css?v=12" rel="stylesheet" />
</head>
<body>

<form id="form1" runat="server">

    <div class="review-page">

        <div class="review-heading">
            <h1>Review your order</h1>
            <p>Please review your details and confirm your booking</p>
        </div>

        <div class="review-layout">

            <div class="review-left">

                <div class="review-card">

                    <h2>Customer Information</h2>

                    <div class="customer-info">
                        <p><label for="txtCustomerName">Name</label><br /><asp:TextBox ID="txtCustomerName" runat="server" MaxLength="150" CssClass="customer-input" ReadOnly="true" /></p>
                        <p><label for="txtCustomerPhone">Phone</label><br /><asp:TextBox ID="txtCustomerPhone" runat="server" MaxLength="30" CssClass="customer-input" ReadOnly="true" /></p>
                        <p><label for="txtCustomerEmail">Email</label><br /><asp:TextBox ID="txtCustomerEmail" runat="server" MaxLength="254" TextMode="Email" CssClass="customer-input" ReadOnly="true" /></p>
                    </div>

                </div>

                <div class="review-card">

                    <h2>Event Information</h2>

                    <div class="event-info">

                        <div class="info-row">
                            <span>Event Type</span>
                            <strong><asp:Label ID="lblEventType" runat="server"></asp:Label></strong>
                        </div>

                        <div class="info-row">
                            <span>Event Date</span>
                            <strong><asp:Label ID="lblEventDate" runat="server"></asp:Label></strong>
                        </div>

                        <div class="info-row">
                            <span>Event Time</span>
                            <strong><asp:Label ID="lblEventTime" runat="server"></asp:Label></strong>
                        </div>

                        <div class="info-row">
                            <span>Guests</span>
                            <strong><asp:Label ID="lblGuests" runat="server"></asp:Label></strong>
                        </div>

                        <div class="info-row">
                            <span>Address</span>
                            <strong><asp:Label ID="lblAddress" runat="server"></asp:Label></strong>
                        </div>

                        <div class="info-row">
                            <span>Suggestions</span>
                            <strong><asp:Label ID="lblSuggestions" runat="server"></asp:Label></strong>
                        </div>

                    </div>

                </div>

                <div class="review-card">

                    <h2>Selected Package</h2>
                    <p><strong><asp:Label ID="lblPackageName" runat="server" /></strong></p>
                    <p>₹<asp:Label ID="lblPackagePrice" runat="server" /> per person</p>
                    <p id="customMenuRow" runat="server" visible="false">Selected dishes: <asp:Label ID="lblCustomMenuItems" runat="server" /></p>
                    <p id="packageItemsRow" runat="server" visible="false">Included dishes: <asp:Label ID="lblPackageItemsSnapshot" runat="server" /></p>

                </div>

            </div>

            <div class="review-right">

                <div class="review-card order-summary-card">

                    <h2>Order Summary</h2>

                    <h3>Package price</h3>
                    <div class="summary-row">
                        <span><asp:Label ID="lblPackagePriceSummary" runat="server" /> × <asp:Label ID="lblGuestCount" runat="server" /> guests</span>
                        <span>₹<asp:Label ID="lblBookingSubtotal" runat="server" /></span>
                    </div>

                    <div class="summary-total">
                        <span>Total</span>
                        <span>₹<asp:Label ID="lblBookingTotal" runat="server" /></span>
                    </div>

                    <div class="terms-section">

                        <asp:CheckBox ID="chkTerms" runat="server" Text="I agree to the" />
                        <a href="Terms.aspx" target="_blank" rel="noopener noreferrer">Terms &amp; Conditions</a>

                        <asp:Label ID="lblTermsError" runat="server" CssClass="review-error"></asp:Label>
                        <asp:Label ID="lblBookingError" runat="server" CssClass="review-error"></asp:Label>

                    </div>

                    <asp:Button
                        ID="btnConfirm"
                        runat="server"
                        Text="Confirm Booking"
                        CssClass="confirm-booking-btn"
                        OnClick="btnConfirm_Click" />

                    <asp:HyperLink
                        ID="lnkBack"
                        runat="server"
                        NavigateUrl="EventDetails.aspx"
                        CssClass="review-back-btn">
                        Back to Event Details
                    </asp:HyperLink>

                </div>

            </div>

        </div>

    </div>

</form>

</body>
</html>
