
<%@ Page Title="Customers Management" Language="C#"
    MasterPageFile="~/Admin/Admin.Master"
    AutoEventWireup="true"
    CodeBehind="Customers.aspx.cs"
    Inherits="MadhuramCatering.Admin.Customers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="customers-page">

        <div class="customers-header">
            <div>
                <h1>Customers Management</h1>
                <p>Registered customer accounts and customers from previous bookings.</p>
            </div>
        </div>

        <div class="customer-summary">

            <div class="customer-summary-card">
                <span>Total Customers</span>
                <asp:Label ID="lblTotalCustomers" runat="server" Text="0" />
            </div>

            <div class="customer-summary-card">
                <span>Active Customers</span>
                <asp:Label ID="lblActiveCustomers" runat="server" Text="0" />
            </div>

            <div class="customer-summary-card">
                <span>New Customers</span>
                <asp:Label ID="lblNewCustomers" runat="server" Text="0" />
            </div>

        </div>

        <asp:Panel ID="pnlCustomerBookings" runat="server" CssClass="customer-table-container customer-booking-details" Visible="false">
            <div class="customer-table-header">
                <div>
                    <h2>Bookings for <asp:Label ID="lblSelectedCustomer" runat="server" /></h2>
                    <p><asp:Label ID="lblSelectedCustomerEmail" runat="server" /></p>
                </div>
                <asp:Button ID="btnCloseCustomerBookings" runat="server" Text="Close" CssClass="customer-reset-btn" OnClick="btnCloseCustomerBookings_Click" CausesValidation="false" />
            </div>
            <div class="customer-grid-wrapper">
                <asp:GridView ID="gvCustomerBookings" runat="server" CssClass="customer-grid" AutoGenerateColumns="False" GridLines="None" EmptyDataText="This customer has no bookings yet.">
                    <Columns>
                        <asp:BoundField DataField="BookingID" HeaderText="Booking ID" />
                        <asp:BoundField DataField="CreatedAt" HeaderText="Requested" DataFormatString="{0:dd MMM yyyy}" />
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
        </asp:Panel>

        <div class="customer-table-container">

            <div class="customer-table-header">

                <h2>All Customers</h2>

                <div class="customer-search">

                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="customer-search-input"
                        placeholder="Search by name, email or phone">
                    </asp:TextBox>

                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="customer-search-btn"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnReset" runat="server"
                        Text="Reset"
                        CssClass="customer-reset-btn"
                        OnClick="btnReset_Click" />

                </div>

            </div>

            <asp:Label ID="lblDatabaseError" runat="server" CssClass="review-error" EnableViewState="false" />

            <div class="customer-grid-wrapper">

                <asp:GridView ID="gvCustomers" runat="server"
                    CssClass="admin-table customer-grid"
                    AutoGenerateColumns="False"
                    GridLines="None"
                    EmptyDataText="No customers available."
                    OnRowCommand="gvCustomers_RowCommand">

                    <Columns>

                        <asp:BoundField DataField="BookingCount"
                            HeaderText="Bookings" />

                        <asp:BoundField DataField="CustomerName"
                            HeaderText="Customer Name" />

                        <asp:BoundField DataField="Email"
                            HeaderText="Email Address" />

                        <asp:BoundField DataField="Phone"
                            HeaderText="Phone Number" />

                        <asp:BoundField DataField="RegistrationDate"
                            HeaderText="Registered"
                            DataFormatString="{0:dd MMM yyyy}" />

                        <asp:BoundField DataField="LatestBookingDate"
                            HeaderText="Latest Booking"
                            DataFormatString="{0:dd MMM yyyy}" />

                        <asp:BoundField DataField="Status"
                            HeaderText="Status" />

                        <asp:TemplateField HeaderText="Bookings">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnViewBookings" runat="server" Text="View bookings"
                                    CssClass="customer-action view-action" CommandName="ViewCustomerBookings"
                                    CommandArgument='<%# Eval("Email") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</asp:Content>
