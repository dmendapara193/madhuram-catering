
<%@ Page Title="Menu Management" Language="C#"
    MasterPageFile="~/Admin/Admin.Master"
    AutoEventWireup="true"
    CodeBehind="MenuManagement.aspx.cs"
    Inherits="MadhuramCatering.Admin.MenuManagement" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="menu-page">

        <div class="menu-header">
            <div>
                <h1>Menu Management</h1>
                <p>Manage the food categories and dishes shown on the customer menu.</p>
            </div>
        </div>

        <div class="menu-form-container">
            <h2>Food Categories</h2>
            <div class="menu-form-grid">
                <div class="menu-form-group">
                    <label>Category Name</label>
                    <asp:TextBox ID="txtCategoryName" runat="server" CssClass="menu-input" MaxLength="80" placeholder="For example, Snacks" />
                </div>
                <div class="menu-form-group">
                    <label>Category Icon</label>
                    <asp:DropDownList ID="ddlCategoryIcon" runat="server" CssClass="menu-input">
                        <asp:ListItem Text="🍽️ General" Value="🍽️" />
                        <asp:ListItem Text="🥗 Starters" Value="🥗" />
                        <asp:ListItem Text="🍛 Meals" Value="🍛" />
                        <asp:ListItem Text="🍮 Sweets" Value="🍮" />
                        <asp:ListItem Text="🥤 Drinks" Value="🥤" />
                    </asp:DropDownList>
                </div>
            </div>
            <div class="menu-form-actions">
                <asp:Button ID="btnAddCategory" runat="server" Text="Add Category" CssClass="menu-save-btn" OnClick="btnAddCategory_Click" />
            </div>
            <asp:Label ID="lblCategoryMessage" runat="server" CssClass="menu-message" />
            <div class="menu-table-wrapper">
                <asp:GridView ID="gvCategories" runat="server" CssClass="admin-table menu-grid" AutoGenerateColumns="False" GridLines="None" EmptyDataText="No categories found." OnRowCommand="gvCategories_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="CategoryName" HeaderText="Category" />
                        <asp:BoundField DataField="Icon" HeaderText="Icon" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate><%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Hidden" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Action">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnToggleCategory" runat="server" CssClass="menu-action edit-action"
                                    Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Hide" : "Show" %>'
                                    CommandName="ToggleCategory" CommandArgument='<%# Eval("CategoryID") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <div class="menu-form-container">

            <h2>Add New Food Item</h2>

            <div class="menu-form-grid">

                <div class="menu-form-group">
                    <label>Food Item Name</label>
                    <asp:TextBox ID="txtItemName" runat="server"
                        CssClass="menu-input"
                        placeholder="Enter food item name">
                    </asp:TextBox>
                </div>

                <div class="menu-form-group">
                    <label>Category</label>
                    <asp:DropDownList ID="ddlCategory" runat="server"
                        CssClass="menu-input">
                        <asp:ListItem Text="Select Category" Value="" />
                    </asp:DropDownList>
                </div>

                <div class="menu-form-group">
                    <label>Price (₹)</label>
                    <asp:TextBox ID="txtPrice" runat="server"
                        CssClass="menu-input"
                        TextMode="Number"
                        placeholder="Enter price">
                    </asp:TextBox>
                </div>

                <div class="menu-form-group">
                    <label>Availability</label>
                    <asp:DropDownList ID="ddlAvailability" runat="server"
                        CssClass="menu-input">
                        <asp:ListItem Text="Available" Value="Available" />
                        <asp:ListItem Text="Unavailable" Value="Unavailable" />
                    </asp:DropDownList>
                </div>

                <div class="menu-form-group menu-full-width">
                    <label>Description</label>
                    <asp:TextBox ID="txtDescription" runat="server"
                        CssClass="menu-input"
                        TextMode="MultiLine"
                        Rows="4"
                        placeholder="Enter food item description">
                    </asp:TextBox>
                </div>

                <div class="menu-form-group menu-full-width">
                    <label for="<%= fileFoodImage.ClientID %>">Food Photo (JPG, PNG, or WebP; up to 5 MB)</label>
                    <asp:FileUpload ID="fileFoodImage" runat="server" CssClass="menu-input menu-file-input" accept=".jpg,.jpeg,.png,.webp" />
                    <asp:Image ID="imgFoodPreview" runat="server" CssClass="admin-upload-preview" AlternateText="Current food photo" Visible="false" />
                    <span class="menu-upload-hint">When editing, leave this empty to keep the current photo.</span>
                </div>

            </div>

            <div class="menu-form-actions">

                <asp:Button ID="btnSave" runat="server"
                    Text="Add Food Item"
                    CssClass="menu-save-btn"
                    OnClick="btnSave_Click" />

                <asp:Button ID="btnClear" runat="server"
                    Text="Clear"
                    CssClass="menu-clear-btn"
                    OnClick="btnClear_Click"
                    CausesValidation="false" />

            </div>

            <asp:Label ID="lblMessage" runat="server"
                CssClass="menu-message">
            </asp:Label>

        </div>

        <div class="menu-table-container">

            <div class="menu-table-header">
                <h2>All Food Items</h2>
            </div>

            <div class="menu-table-wrapper">

                <asp:GridView ID="gvMenu" runat="server"
                    CssClass="admin-table menu-grid"
                    AutoGenerateColumns="False"
                    GridLines="None"
                    EmptyDataText="No food items available."
                    OnRowCommand="gvMenu_RowCommand">

                    <Columns>

                        <asp:TemplateField HeaderText="Photo">
                            <ItemTemplate>
                                <asp:Image ID="imgFoodItem" runat="server" CssClass="admin-grid-thumbnail"
                                    ImageUrl='<%# ResolveUrl(Convert.ToString(Eval("ImageUrl"))) %>'
                                    AlternateText='<%#: Eval("ItemName") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="ItemID"
                            HeaderText="Item ID" />

                        <asp:BoundField DataField="ItemName"
                            HeaderText="Food Item" />

                        <asp:BoundField DataField="Category"
                            HeaderText="Category" />

                        <asp:BoundField DataField="Price"
                            HeaderText="Price"
                            DataFormatString="₹{0:N2}" />

                        <asp:BoundField DataField="Availability"
                            HeaderText="Availability" />

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>

                                <asp:LinkButton ID="btnEdit" runat="server"
                                    Text="Edit"
                                    CssClass="menu-action edit-action"
                                    CommandName="EditItem"
                                    CommandArgument='<%# Eval("ItemID") %>' />

                                <asp:LinkButton ID="btnDelete" runat="server"
                                    Text="Delete"
                                    CssClass="menu-action delete-action"
                                    CommandName="DeleteItem"
                                    CommandArgument='<%# Eval("ItemID") %>'
                                    OnClientClick="return confirm('Are you sure you want to delete this food item?');" />

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</asp:Content>
