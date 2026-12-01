<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="BookingConfirmation.aspx.cs" Inherits="MadhuramCatering.Customer.BookingConfirmation" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Booking Confirmed | Madhuram Catering</title>
    <link href="../Styles/style.css?v=12" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <div class="confirm-page">
            <div class="confirm-card">

                <div class="confirm-icon">
                    &#10003;
                </div>

                <h1>Booking Request Submitted</h1>

                <p class="confirm-message">
                    Your booking request has been received and is pending review. Your order is confirmed only after the owner approves it.
                </p>

                <p class="confirm-payment-note">
                    Payment is collected offline after confirmation. This website does not accept online payments. Package prices are fixed and cannot be bargained down.
                </p>

                <div class="confirm-booking-id">
                    Booking ID:
                    <asp:Label ID="lblBookingId" runat="server"></asp:Label>
                </div>

                <div class="confirm-details">

                    <div class="confirm-row">
                        <span>Booking Status</span>
                        <strong>Pending review</strong>
                    </div>

                    <div class="confirm-row">
                        <span>Customer Name</span>
                        <strong>
                            <asp:Label ID="lblCustomerName" runat="server"></asp:Label>
                        </strong>
                    </div>

                    <div class="confirm-row">
                        <span>Event</span>
                        <strong>
                            <asp:Label ID="lblEventType" runat="server"></asp:Label>
                        </strong>
                    </div>

                    <div class="confirm-row">
                        <span>Date</span>
                        <strong>
                            <asp:Label ID="lblEventDate" runat="server"></asp:Label>
                        </strong>
                    </div>

                    <div class="confirm-row">
                        <span>Guests</span>
                        <strong>
                            <asp:Label ID="lblGuests" runat="server"></asp:Label>
                        </strong>
                    </div>

                    <div class="confirm-row confirm-total">
                        <span>Amount</span>
                        <strong>
                            <asp:Label ID="lblAmount" runat="server"></asp:Label>
                        </strong>
                    </div>

                </div>

                <div class="confirm-actions">
                    <asp:HyperLink ID="lnkHome" runat="server"
                       NavigateUrl="~/Customer/Home.aspx"
                        CssClass="confirm-home-btn">
                        Go to Home
                    </asp:HyperLink>
                </div>

            </div>
        </div>

    </form>
</body>
</html>
