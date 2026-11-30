<%@ Page Title="My Bookings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyBookings.aspx.cs" Inherits="MadhuramCatering.Customer.MyBookings" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <section class="my-bookings-page">
        <div class="my-bookings-heading">
            <div>
                <h1>My Bookings</h1>
                <p>Review your booking requests and their latest status.</p>
            </div>
            <a href="Packages.aspx" class="book-btn">Book a Package</a>
        </div>

        <asp:Label ID="lblBookingsMessage" runat="server" CssClass="my-bookings-message" />
        <asp:Panel ID="pnlNoBookings" runat="server" CssClass="no-bookings-card" Visible="false">
            <h2>No bookings yet</h2>
            <p>Your package and custom menu bookings will appear here.</p>
            <a href="Packages.aspx" class="btn-orange">Browse Packages</a>
        </asp:Panel>

        <div class="my-bookings-table-wrap">
            <asp:GridView ID="gvMyBookings" runat="server" CssClass="my-bookings-grid" AutoGenerateColumns="False" GridLines="None" Visible="false">
                <Columns>
                    <asp:BoundField DataField="BookingID" HeaderText="Booking" />
                    <asp:BoundField DataField="CreatedAt" HeaderText="Requested" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="EventType" HeaderText="Event" />
                    <asp:BoundField DataField="EventDate" HeaderText="Event Date" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:TemplateField HeaderText="Package / Menu">
                        <ItemTemplate>
                            <strong><%#: Eval("PackageName") %></strong>
                            <asp:Label ID="lblCustomDishes" runat="server" CssClass="booking-dish-list" Text='<%# Eval("CustomMenuItems") == DBNull.Value ? "" : Server.HtmlEncode(Convert.ToString(Eval("CustomMenuItems"))) %>' />
                            <asp:Label ID="lblPackageDishes" runat="server" CssClass="booking-dish-list" Text='<%# Eval("PackageItemsSnapshot") == DBNull.Value ? "" : "Included: " + Server.HtmlEncode(Convert.ToString(Eval("PackageItemsSnapshot"))) %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="Guests" HeaderText="Guests" />
                    <asp:BoundField DataField="Amount" HeaderText="Amount" DataFormatString="₹{0:N2}" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='customer-booking-status <%#: Convert.ToString(Eval("Status")).ToLowerInvariant() %>'><%#: Eval("Status") %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </section>
</asp:Content>
