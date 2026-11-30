
<%@ Page Title="Booking Management" Language="C#"
    MasterPageFile="~/Admin/Admin.Master"
    AutoEventWireup="true"
    CodeBehind="Booking.aspx.cs"
    Inherits="MadhuramCatering.Admin.Booking" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="booking-page">

        <div class="booking-header">
            <div>
                <h1>Booking Management</h1>
                <p>View and manage all customer bookings.</p>
            </div>
        </div>

        <div class="booking-summary">

            <div class="booking-summary-card">
                <span>Total Bookings</span>
                <asp:Label ID="lblTotalBookings" runat="server" Text="0" />
            </div>

            <div class="booking-summary-card">
                <span>Pending</span>
                <asp:Label ID="lblPendingBookings" runat="server" Text="0" />
            </div>

            <div class="booking-summary-card">
                <span>Confirmed</span>
                <asp:Label ID="lblConfirmedBookings" runat="server" Text="0" />
            </div>

            <div class="booking-summary-card">
                <span>Completed</span>
                <asp:Label ID="lblCompletedBookings" runat="server" Text="0" />
            </div>

        </div>

        <div class="booking-table-container">

            <asp:Label ID="lblDatabaseError" runat="server" CssClass="review-error" EnableViewState="false" />

            <div class="booking-table-header">
                <h2>All Bookings</h2>

                <div class="booking-search">

                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="booking-search-input"
                        placeholder="Search by customer or booking ID">
                    </asp:TextBox>

                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="booking-search-btn"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnReset" runat="server"
                        Text="Reset"
                        CssClass="booking-reset-btn"
                        OnClick="btnReset_Click" />

                </div>
            </div>

            <div class="booking-grid-wrapper">

                <asp:GridView ID="gvBookings" runat="server"
                    CssClass="admin-table booking-grid"
                    AutoGenerateColumns="False"
                    EmptyDataText="No bookings available."
                    GridLines="None"
                    OnRowCommand="gvBookings_RowCommand">

                    <Columns>

                        <asp:BoundField DataField="BookingID"
                            HeaderText="Booking ID" />

                        <asp:BoundField DataField="CustomerName"
                            HeaderText="Customer" />

                        <asp:BoundField DataField="EventType"
                            HeaderText="Event Type" />

                        <asp:BoundField DataField="EventDate"
                            HeaderText="Event Date"
                            DataFormatString="{0:dd MMM yyyy}" />

                        <asp:BoundField DataField="Guests"
                            HeaderText="Guests" />

                        <asp:BoundField DataField="PackageName"
                            HeaderText="Package / Menu" />

                        <asp:BoundField DataField="CustomMenuItems"
                            HeaderText="Custom dishes" />

                        <asp:BoundField DataField="PackageItemsSnapshot"
                            HeaderText="Package dishes" />

                        <asp:BoundField DataField="Amount"
                            HeaderText="Amount"
                            DataFormatString="₹{0:N2}" />

                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <span class="booking-status">
                                    <%#: Eval("Status") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>

                                <asp:DropDownList ID="ddlStatus" runat="server" SelectedValue='<%# Bind("Status") %>'>
                                    <asp:ListItem Value="Pending" Text="Pending" />
                                    <asp:ListItem Value="Confirmed" Text="Confirmed" />
                                    <asp:ListItem Value="Completed" Text="Completed" />
                                    <asp:ListItem Value="Cancelled" Text="Cancelled" />
                                </asp:DropDownList>

                                <asp:LinkButton ID="btnSaveStatus" runat="server"
                                    Text="Save status"
                                    CssClass="booking-action edit-action"
                                    CommandName="UpdateBookingStatus"
                                    CommandArgument='<%# Eval("BookingID") %>' />

                                <asp:LinkButton ID="btnDelete" runat="server"
                                    Text="Delete"
                                    CssClass="booking-action delete-action"
                                    CommandName="DeleteBooking"
                                    CommandArgument='<%# Eval("BookingID") %>'
                                    OnClientClick="return confirm('Are you sure you want to delete this booking?');" />

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</asp:Content>
