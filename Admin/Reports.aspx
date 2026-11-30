
<%@ Page Title="Reports" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="MadhuramCatering.Admin.Reports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="reports-page">

        <div class="reports-header">
            <div>
                <h2>Reports & Analytics</h2>
                <p>View booking performance and payment summaries.</p>
            </div>

        </div>

        <div class="reports-filter">

            <div class="reports-filter-group">
                <label>From Date</label>
                <asp:TextBox ID="txtFromDate" runat="server"
                    TextMode="Date" CssClass="reports-input">
                </asp:TextBox>
            </div>

            <div class="reports-filter-group">
                <label>To Date</label>
                <asp:TextBox ID="txtToDate" runat="server"
                    TextMode="Date" CssClass="reports-input">
                </asp:TextBox>
            </div>

            <div class="reports-filter-group">
                <label>Report Type</label>
                <asp:DropDownList ID="ddlReportType" runat="server"
                    CssClass="reports-input">
                    <asp:ListItem Text="All Booking Statuses" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Pending" Value="Pending"></asp:ListItem>
                    <asp:ListItem Text="Confirmed" Value="Confirmed"></asp:ListItem>
                    <asp:ListItem Text="Completed" Value="Completed"></asp:ListItem>
                    <asp:ListItem Text="Cancelled" Value="Cancelled"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="reports-filter-actions">
                <asp:Button ID="btnGenerate" runat="server"
                    Text="Generate Report"
                    CssClass="reports-generate-btn"
                    OnClick="btnGenerate_Click" />

                <asp:Button ID="btnClear" runat="server"
                    Text="Clear"
                    CssClass="reports-clear-btn"
                    OnClick="btnClear_Click" />
            </div>

        </div>

        <asp:Label ID="lblReportMessage" runat="server"
            CssClass="reports-message">
        </asp:Label>

        <div class="reports-summary">

            <div class="reports-card">
                <div class="reports-card-icon">▣</div>
                <div>
                    <p>Total Bookings</p>
                    <h3>
                        <asp:Label ID="lblTotalBookings" runat="server" Text="0"></asp:Label>
                    </h3>
                </div>
            </div>

            <div class="reports-card">
                <div class="reports-card-icon">✓</div>
                <div>
                    <p>Confirmed Bookings</p>
                    <h3>
                        <asp:Label ID="lblConfirmedBookings" runat="server" Text="0"></asp:Label>
                    </h3>
                </div>
            </div>

            <div class="reports-card">
                <div class="reports-card-icon">◷</div>
                <div>
                    <p>Pending Bookings</p>
                    <h3>
                        <asp:Label ID="lblPendingBookings" runat="server" Text="0"></asp:Label>
                    </h3>
                </div>
            </div>

            <div class="reports-card">
                <div class="reports-card-icon">₹</div>
                <div>
                    <p>Booking Value (excluding cancelled)</p>
                    <h3>
                        <asp:Label ID="lblTotalRevenue" runat="server" Text="₹0"></asp:Label>
                    </h3>
                </div>
            </div>

        </div>

        <div class="reports-content-grid">

            <div class="reports-panel">

                <div class="reports-panel-header">
                    <h3>Booking Status Summary</h3>
                </div>

                <div class="reports-status-list">

                    <div class="reports-status-row">
                        <span class="status-dot confirmed-dot"></span>
                        <span>Confirmed</span>
                        <strong>
                            <asp:Label ID="lblStatusConfirmed" runat="server" Text="0"></asp:Label>
                        </strong>
                    </div>

                    <div class="reports-status-row">
                        <span class="status-dot pending-dot"></span>
                        <span>Pending</span>
                        <strong>
                            <asp:Label ID="lblStatusPending" runat="server" Text="0"></asp:Label>
                        </strong>
                    </div>

                    <div class="reports-status-row">
                        <span class="status-dot completed-dot"></span>
                        <span>Completed</span>
                        <strong>
                            <asp:Label ID="lblStatusCompleted" runat="server" Text="0"></asp:Label>
                        </strong>
                    </div>

                    <div class="reports-status-row">
                        <span class="status-dot cancelled-dot"></span>
                        <span>Cancelled</span>
                        <strong>
                            <asp:Label ID="lblStatusCancelled" runat="server" Text="0"></asp:Label>
                        </strong>
                    </div>

                </div>

            </div>

            <div class="reports-panel">
                <div class="reports-panel-header">
                    <h3>Payment Summary</h3>
                </div>
                <div class="reports-payment-summary">
                    <div>
                        <p>Completed Payments</p>
                        <h3><asp:Label ID="lblPaidAmount" runat="server" Text="₹0"></asp:Label></h3>
                    </div>
                    <div>
                        <p>Pending Payments</p>
                        <h3><asp:Label ID="lblUnpaidAmount" runat="server" Text="₹0"></asp:Label></h3>
                    </div>
                    <div>
                        <p>Refunded Amount</p>
                        <h3><asp:Label ID="lblRefundedAmount" runat="server" Text="₹0"></asp:Label></h3>
                    </div>
                </div>
            </div>

        </div>

        <div class="reports-panel reports-table-panel">

            <div class="reports-panel-header">
                <h3>Report Details</h3>
            </div>

            <div class="reports-table-wrapper">

                <asp:GridView ID="gvReports" runat="server"
                    CssClass="admin-table reports-table"
                    AutoGenerateColumns="False"
                    GridLines="None"
                    EmptyDataText="No report records found.">

                    <Columns>

                        <asp:BoundField DataField="BookingID"
                            HeaderText="Booking ID" />

                        <asp:BoundField DataField="CustomerName"
                            HeaderText="Customer Name" />

                        <asp:BoundField DataField="EventType"
                            HeaderText="Event Type" />

                        <asp:BoundField DataField="EventDate"
                            HeaderText="Event Date"
                            DataFormatString="{0:dd MMM yyyy}" />

                        <asp:BoundField DataField="Guests"
                            HeaderText="Guests" />

                        <asp:BoundField DataField="Amount"
                            HeaderText="Amount"
                            DataFormatString="₹{0:N2}" />

                        <asp:BoundField DataField="BookingStatus"
                            HeaderText="Booking Status" />

                        <asp:BoundField DataField="PackageName"
                            HeaderText="Package" />

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</asp:Content>
