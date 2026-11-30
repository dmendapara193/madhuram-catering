<%@ Page Title="Event Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="EventDetails.aspx.cs" Inherits="MadhuramCatering.Customer.EventDetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="event-page">

        <div class="event-heading">
            <h1>Event Details</h1>
            <p>Tell us about your event</p>
        </div>

        <div class="event-layout">

            <div class="event-form-card">

                <div class="event-form-grid">

                    <div class="event-field">
                        <asp:Label ID="lblEventDate" runat="server" Text="Event Date"></asp:Label>
                        <asp:TextBox ID="txtEventDate" runat="server" TextMode="Date" CssClass="event-input"></asp:TextBox>
                        <asp:Label ID="errEventDate" runat="server" CssClass="event-error"></asp:Label>
                    </div>

                    <div class="event-field">
                        <asp:Label ID="lblEventTime" runat="server" Text="Event Time"></asp:Label>
                        <asp:TextBox ID="txtEventTime" runat="server" TextMode="Time" CssClass="event-input"></asp:TextBox>
                        <asp:Label ID="errEventTime" runat="server" CssClass="event-error"></asp:Label>
                    </div>

                    <div class="event-field">
                        <asp:Label ID="lblEventType" runat="server" Text="Event Type"></asp:Label>
                        <asp:DropDownList ID="ddlEventType" runat="server" CssClass="event-input">
                            <asp:ListItem Text="Select Event Type" Value=""></asp:ListItem>
                            <asp:ListItem Text="Wedding" Value="Wedding"></asp:ListItem>
                            <asp:ListItem Text="Birthday Party" Value="Birthday Party"></asp:ListItem>
                            <asp:ListItem Text="Corporate Event" Value="Corporate Event"></asp:ListItem>
                            <asp:ListItem Text="Other" Value="Other"></asp:ListItem>
                        </asp:DropDownList>
                        <asp:Label ID="errEventType" runat="server" CssClass="event-error"></asp:Label>
                    </div>

                    <div class="event-field">
                        <asp:Label ID="lblGuests" runat="server" Text="No Of Guest"></asp:Label>
                        <asp:TextBox ID="txtGuests" runat="server" TextMode="Number" CssClass="event-input" oninput="updateBookingEstimate()"></asp:TextBox>
                        <asp:Label ID="errGuests" runat="server" CssClass="event-error"></asp:Label>
                    </div>

                    <div class="event-field">
                        <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                        <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" CssClass="event-input event-textarea"></asp:TextBox>
                        <asp:Label ID="errAddress" runat="server" CssClass="event-error"></asp:Label>
                    </div>

                    <div class="event-field">
                        <asp:Label ID="lblSuggestions" runat="server" Text="Suggestions"></asp:Label>
                        <asp:TextBox ID="txtSuggestions" runat="server" TextMode="MultiLine" CssClass="event-input event-textarea" placeholder="Any special requirements?"></asp:TextBox>
                    </div>

                </div>

                <div class="event-buttons">
                    <asp:HyperLink ID="lnkBack" runat="server" NavigateUrl="OrderSummary.aspx" CssClass="event-back">
                        Back
                    </asp:HyperLink>

                    <asp:Button ID="btnContinue" runat="server" Text="Continue" CssClass="event-continue" OnClick="btnContinue_Click" />
                </div>

            </div>

            <div class="event-price-card">

                <h3>Price Details</h3>

                <div class="event-price-row">
                    <span>Package</span>
                    <span><asp:Label ID="lblPackageName" runat="server" /></span>
                </div>

                <div class="event-price-row">
                    <span>Price per guest</span>
                    <span>₹<asp:Label ID="lblPricePerPerson" runat="server" /></span>
                </div>

                <div class="event-price-total">
                    <span>Estimated package total</span>
                    <span>₹<asp:Label ID="lblEstimatedTotal" runat="server" Text="Enter guest count" /></span>
                </div>

            </div>

        </div>

    </div>

    <script type="text/javascript">
        function updateBookingEstimate() {
            var guestInput = document.getElementById('<%= txtGuests.ClientID %>');
            var priceLabel = document.getElementById('<%= lblPricePerPerson.ClientID %>');
            var totalLabel = document.getElementById('<%= lblEstimatedTotal.ClientID %>');
            var guests = parseInt(guestInput.value, 10);
            var price = parseFloat(priceLabel.textContent.replace(/,/g, ''));

            if (!guests || guests < 1 || isNaN(price)) {
                totalLabel.textContent = 'Enter guest count';
                return;
            }

            totalLabel.textContent = (price * guests).toLocaleString('en-IN', {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2
            });
        }

        document.addEventListener('DOMContentLoaded', updateBookingEstimate);
    </script>

</asp:Content>
