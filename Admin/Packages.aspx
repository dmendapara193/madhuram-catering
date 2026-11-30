
<%@ Page Title="Packages Management" Language="C#"
    MasterPageFile="~/Admin/Admin.Master"
    AutoEventWireup="true"
    CodeBehind="Packages.aspx.cs"
    Inherits="MadhuramCatering.Admin.Packages" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="packages-page">

        <div class="packages-header">
            <div>
                <h1>Packages Management</h1>
                <p>Create and manage your catering packages.</p>
            </div>
        </div>

        <div class="package-form-container">

            <h2>Add New Package</h2>

            <div class="package-form-grid">

                <div class="package-form-group">
                    <label>Package Name</label>
                    <asp:TextBox ID="txtPackageName" runat="server"
                        CssClass="package-input"
                        placeholder="Enter package name">
                    </asp:TextBox>
                </div>

                <div class="package-form-group">
                    <label>Price Per Person (₹)</label>
                    <asp:TextBox ID="txtPrice" runat="server"
                        CssClass="package-input"
                        TextMode="Number"
                        placeholder="Enter price">
                    </asp:TextBox>
                </div>

                <div class="package-form-group">
                    <label>Minimum Guests</label>
                    <asp:TextBox ID="txtMinGuests" runat="server"
                        CssClass="package-input"
                        TextMode="Number"
                        placeholder="Minimum guests">
                    </asp:TextBox>
                </div>

                <div class="package-form-group">
                    <label>Maximum Guests</label>
                    <asp:TextBox ID="txtMaxGuests" runat="server"
                        CssClass="package-input"
                        TextMode="Number"
                        placeholder="Maximum guests">
                    </asp:TextBox>
                </div>

                <div class="package-form-group package-full-width">
                    <label>Package Description</label>
                    <asp:TextBox ID="txtDescription" runat="server"
                        CssClass="package-input"
                        TextMode="MultiLine"
                        Rows="4"
                        placeholder="Enter package description">
                    </asp:TextBox>
                </div>

                <div class="package-form-group package-full-width">
                    <label>Included Food Items</label>
                    <p class="package-items-help">Select the dishes customers receive with this package.</p>
                    <asp:CheckBoxList ID="cblPackageItems" runat="server" CssClass="package-items-list"
                        RepeatLayout="UnorderedList" RepeatDirection="Vertical" />
                </div>

                <div class="package-form-group package-full-width">
                    <label for="<%= filePackageImage.ClientID %>">Package Photo (JPG, PNG, or WebP; up to 5 MB)</label>
                    <asp:FileUpload ID="filePackageImage" runat="server" CssClass="package-input package-file-input" accept=".jpg,.jpeg,.png,.webp" />
                    <asp:Image ID="imgPackagePreview" runat="server" CssClass="admin-upload-preview" AlternateText="Current package photo" Visible="false" />
                    <span class="package-upload-hint">When editing, leave this empty to keep the current photo.</span>
                </div>

                <div class="package-form-group package-full-width">
                    <label>Package Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server"
                        CssClass="package-input">
                        <asp:ListItem Text="Active" Value="Active" />
                        <asp:ListItem Text="Inactive" Value="Inactive" />
                    </asp:DropDownList>
                </div>

            </div>

            <div class="package-form-actions">

                <asp:Button ID="btnSave" runat="server"
                    Text="Add Package"
                    CssClass="package-save-btn"
                    OnClick="btnSave_Click" />

                <asp:Button ID="btnClear" runat="server"
                    Text="Clear"
                    CssClass="package-clear-btn"
                    OnClick="btnClear_Click"
                    CausesValidation="false" />

            </div>

            <asp:Label ID="lblMessage" runat="server"
                CssClass="package-message">
            </asp:Label>
            <asp:HiddenField ID="hfPackageId" runat="server" />

        </div>

        <div class="package-table-container">

            <div class="package-table-header">
                <h2>All Packages</h2>
            </div>

            <div class="package-table-wrapper">

                <asp:GridView ID="gvPackages" runat="server"
                    CssClass="admin-table package-grid"
                    AutoGenerateColumns="False"
                    GridLines="None"
                    EmptyDataText="No packages available."
                    OnRowCommand="gvPackages_RowCommand">

                    <Columns>

                        <asp:TemplateField HeaderText="Photo">
                            <ItemTemplate>
                                <asp:Image ID="imgPackage" runat="server" CssClass="admin-grid-thumbnail"
                                    ImageUrl='<%# ResolveUrl(Convert.ToString(Eval("PackageImageUrl"))) %>'
                                    AlternateText='<%#: Eval("PackageName") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="PackageID"
                            HeaderText="Package ID" />

                        <asp:BoundField DataField="PackageName"
                            HeaderText="Package Name" />

                        <asp:BoundField DataField="IncludedItems"
                            HeaderText="Included Food Items" />

                        <asp:BoundField DataField="Price"
                            HeaderText="Price Per Person"
                            DataFormatString="₹{0:N2}" />

                        <asp:BoundField DataField="MinGuests"
                            HeaderText="Min Guests" />

                        <asp:BoundField DataField="MaxGuests"
                            HeaderText="Max Guests" />

                        <asp:BoundField DataField="Status"
                            HeaderText="Status" />

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>

                                <asp:LinkButton ID="btnEdit" runat="server"
                                    Text="Edit"
                                    CssClass="package-action edit-action"
                                    CommandName="EditPackage"
                                    CommandArgument='<%# Eval("PackageID") %>' />

                                <asp:LinkButton ID="btnDelete" runat="server"
                                    Text="Delete"
                                    CssClass="package-action delete-action"
                                    CommandName="DeletePackage"
                                    CommandArgument='<%# Eval("PackageID") %>'
                                    OnClientClick="return confirm('Are you sure you want to delete this package?');" />

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</asp:Content>
