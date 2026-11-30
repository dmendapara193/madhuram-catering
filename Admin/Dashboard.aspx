
<%@ Page Title="Dashboard" Language="C#"
    MasterPageFile="~/Admin/Admin.Master"
    AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs"
    Inherits="MadhuramCatering.Admin.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="dashboard-page">

        <div class="dashboard-header">
            <div>
                <h1>Dashboard</h1>
                <p>Welcome to Madhuram Catering Admin Panel</p>
            </div>
        </div>

        <div class="welcome-box">
            <h2>Welcome Back, Admin!</h2>
            <p>Manage your bookings, packages, menus, customers and payments from one place.</p>
        </div>

        <div class="dashboard-cards">

            <div class="dashboard-card">
                <div class="dashboard-card-icon booking-icon">B</div>
                <div class="dashboard-card-info">
                    <h3>Total Bookings</h3>
                    <asp:Label ID="lblTotalBookings" runat="server"
                        CssClass="dashboard-card-value" Text="0">
                    </asp:Label>
                    <p>Customer bookings</p>
                </div>
            </div>

            <div class="dashboard-card">
                <div class="dashboard-card-icon pending-icon">P</div>
                <div class="dashboard-card-info">
                    <h3>Pending Bookings</h3>
                    <asp:Label ID="lblPendingBookings" runat="server"
                        CssClass="dashboard-card-value" Text="0">
                    </asp:Label>
                    <p>Awaiting approval</p>
                </div>
            </div>

            <div class="dashboard-card">
                <div class="dashboard-card-icon customer-icon">C</div>
                <div class="dashboard-card-info">
                    <h3>Total Customers</h3>
                    <asp:Label ID="lblTotalCustomers" runat="server"
                        CssClass="dashboard-card-value" Text="0">
                    </asp:Label>
                    <p>Registered accounts</p>
                </div>
            </div>

            <div class="dashboard-card">
                <div class="dashboard-card-icon revenue-icon">₹</div>
                <div class="dashboard-card-info">
                    <h3>Booking Value</h3>
                    <asp:Label ID="lblTotalRevenue" runat="server"
                        CssClass="dashboard-card-value" Text="₹0">
                    </asp:Label>
                    <p>Booking value, excluding cancellations</p>
                </div>
            </div>

        </div>

        <div class="dashboard-section dashboard-recent-section">
            <div class="dashboard-recent-heading">
                <h2>Recent Bookings</h2>
                <a href="Booking.aspx">View all bookings</a>
            </div>
            <asp:Label ID="lblRecentBookingsMessage" runat="server" CssClass="dashboard-recent-message" />
            <div class="dashboard-recent-table-wrap">
                <asp:GridView ID="gvRecentBookings" runat="server" CssClass="admin-table dashboard-recent-table" AutoGenerateColumns="False" GridLines="None" EmptyDataText="No customer bookings yet.">
                    <Columns>
                        <asp:BoundField DataField="BookingID" HeaderText="Booking ID" />
                        <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                        <asp:BoundField DataField="EventType" HeaderText="Event" />
                        <asp:BoundField DataField="EventDate" HeaderText="Event Date" DataFormatString="{0:dd MMM yyyy}" />
                        <asp:BoundField DataField="PackageName" HeaderText="Package / Menu" />
                        <asp:BoundField DataField="CustomMenuItems" HeaderText="Custom Dishes" />
                        <asp:BoundField DataField="PackageItemsSnapshot" HeaderText="Package Dishes" />
                        <asp:BoundField DataField="Guests" HeaderText="Guests" />
                        <asp:BoundField DataField="Amount" HeaderText="Amount" DataFormatString="₹{0:N2}" />
                        <asp:BoundField DataField="Status" HeaderText="Status" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <div class="dashboard-section">

            <h2>Quick Actions</h2>

            <div class="quick-links">

                <a href="Booking.aspx" class="quick-link">
                    <span class="quick-link-icon">B</span>
                    <div>
                        <h3>Manage Bookings</h3>
                        <p>View and update customer bookings</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

                <a href="Packages.aspx" class="quick-link">
                    <span class="quick-link-icon">P</span>
                    <div>
                        <h3>Manage Packages</h3>
                        <p>Add, edit and remove catering packages</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

                <a href="MenuManagement.aspx" class="quick-link">
                    <span class="quick-link-icon">M</span>
                    <div>
                        <h3>Menu Management</h3>
                        <p>Manage food items and menus</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

                <a href="Customers.aspx" class="quick-link">
                    <span class="quick-link-icon">C</span>
                    <div>
                        <h3>Customers</h3>
                        <p>View registered customer details</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

                <a href="Payments.aspx" class="quick-link">
                    <span class="quick-link-icon">₹</span>
                    <div>
                        <h3>Payments</h3>
                        <p>Track customer payment records</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

                <a href="Reports.aspx" class="quick-link">
                    <span class="quick-link-icon">R</span>
                    <div>
                        <h3>Reports</h3>
                        <p>View booking and revenue reports</p>
                    </div>
                    <span class="quick-arrow">›</span>
                </a>

            </div>

        </div>

    </div>

</asp:Content>
