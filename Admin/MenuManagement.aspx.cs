using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    public partial class MenuManagement : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindCategories();
                LoadMenuItems();
            }
        }

        private void BindCategories()
        {
            const string sql = "SELECT CategoryID, CategoryName, Icon, IsActive FROM dbo.FoodCategories ORDER BY CategoryName;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
                {
                    DataTable categories = new DataTable();
                    adapter.Fill(categories);
                    gvCategories.DataSource = categories;
                    gvCategories.DataBind();

                    ddlCategory.Items.Clear();
                    ddlCategory.Items.Add(new ListItem("Select Category", ""));
                    ddlCategory.DataSource = categories;
                    ddlCategory.DataTextField = "CategoryName";
                    ddlCategory.DataValueField = "CategoryID";
                    ddlCategory.DataBind();
                    ddlCategory.Items.Insert(0, new ListItem("Select Category", ""));
                }
            }
            catch (SqlException)
            {
                lblCategoryMessage.Text = "Categories are unavailable. Run the updated CateringDatabase.sql script.";
            }
        }

        private void LoadMenuItems()
        {
            const string sql = @"SELECT i.ItemID, i.ItemName, c.CategoryName AS Category, i.Price,
                    CASE WHEN i.ImagePath IS NULL OR i.ImagePath=N'' THEN N'~/Images/c1.jpg'
                         WHEN i.ImagePath LIKE N'~/%' THEN i.ImagePath
                         ELSE N'~/Images/' + i.ImagePath END AS ImageUrl,
                    CASE WHEN i.IsAvailable=1 THEN N'Available' ELSE N'Unavailable' END AS Availability
                FROM dbo.FoodItems i INNER JOIN dbo.FoodCategories c ON c.CategoryID=i.CategoryID
                ORDER BY c.CategoryName, i.ItemName;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
                {
                    DataTable items = new DataTable();
                    adapter.Fill(items);
                    gvMenu.DataSource = items;
                    gvMenu.DataBind();
                }
            }
            catch (SqlException)
            {
                gvMenu.DataSource = null;
                gvMenu.DataBind();
                lblMessage.Text = "Food items are unavailable. Run the updated CateringDatabase.sql script.";
            }
        }

        protected void btnAddCategory_Click(object sender, EventArgs e)
        {
            string name = txtCategoryName.Text.Trim();
            if (name.Length == 0 || name.Length > 80)
            {
                lblCategoryMessage.Text = "Enter a category name (up to 80 characters).";
                return;
            }

            const string sql = "INSERT INTO dbo.FoodCategories (CategoryName, Icon) VALUES (@Name, @Icon);";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@Name", SqlDbType.NVarChar, 80).Value = name;
                    command.Parameters.Add("@Icon", SqlDbType.NVarChar, 20).Value = ddlCategoryIcon.SelectedValue;
                    connection.Open();
                    command.ExecuteNonQuery();
                }
                txtCategoryName.Text = "";
                lblCategoryMessage.Text = "Category added. Add food items to make it visible to customers.";
                BindCategories();
                LoadMenuItems();
            }
            catch (SqlException ex)
            {
                lblCategoryMessage.Text = ex.Number == 2601 || ex.Number == 2627
                    ? "A category with that name already exists."
                    : "Could not save the category. Check the database and try again.";
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string itemName = txtItemName.Text.Trim();
            string description = txtDescription.Text.Trim();
            int categoryId;
            decimal price;
            if (itemName.Length == 0 || itemName.Length > 120 || description.Length == 0 || description.Length > 500 ||
                !int.TryParse(ddlCategory.SelectedValue, out categoryId) ||
                !decimal.TryParse(txtPrice.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out price) || price <= 0)
            {
                lblMessage.Text = "Enter a name, active category, valid price, and description (up to 500 characters).";
                return;
            }

            bool isAvailable = ddlAvailability.SelectedValue == "Available";
            bool editing = ViewState["EditingItemID"] != null;
            string imagePath;
            try
            {
                imagePath = ImageUploadHelper.Save(fileFoodImage, "~/Uploads/MenuImages");
            }
            catch (InvalidOperationException ex)
            {
                lblMessage.Text = ex.Message;
                return;
            }

            string sql = editing
                ? @"UPDATE dbo.FoodItems SET ItemName=@Name, CategoryID=@CategoryID, Price=@Price,
                    Description=@Description, IsAvailable=@Available,
                    ImagePath=COALESCE(@ImagePath, ImagePath) WHERE ItemID=@ItemID;"
                : @"INSERT INTO dbo.FoodItems (ItemName, CategoryID, Price, Description, ImagePath, IsAvailable)
                    VALUES (@Name, @CategoryID, @Price, @Description, COALESCE(@ImagePath, N'c1.jpg'), @Available);";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@Name", SqlDbType.NVarChar, 120).Value = itemName;
                    command.Parameters.Add("@CategoryID", SqlDbType.Int).Value = categoryId;
                    SqlParameter priceParameter = command.Parameters.Add("@Price", SqlDbType.Decimal);
                    priceParameter.Precision = 10;
                    priceParameter.Scale = 2;
                    priceParameter.Value = price;
                    command.Parameters.Add("@Description", SqlDbType.NVarChar, 500).Value = description;
                    command.Parameters.Add("@Available", SqlDbType.Bit).Value = isAvailable;
                    command.Parameters.Add("@ImagePath", SqlDbType.NVarChar, 260).Value = (object)imagePath ?? DBNull.Value;
                    if (editing)
                        command.Parameters.Add("@ItemID", SqlDbType.Int).Value = Convert.ToInt32(ViewState["EditingItemID"]);
                    connection.Open();
                    command.ExecuteNonQuery();
                }
                ClearForm();
                lblMessage.Text = editing ? "Food item updated." : "Food item added.";
                LoadMenuItems();
            }
            catch (SqlException)
            {
                lblMessage.Text = "Could not save the food item. Check the database and try again.";
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            lblMessage.Text = "";
        }

        private void ClearForm()
        {
            ViewState.Remove("EditingItemID");
            txtItemName.Text = "";
            if (ddlCategory.Items.Count > 0) ddlCategory.SelectedIndex = 0;
            txtPrice.Text = "";
            ddlAvailability.SelectedValue = "Available";
            txtDescription.Text = "";
            imgFoodPreview.ImageUrl = "";
            imgFoodPreview.Visible = false;
            btnSave.Text = "Add Food Item";
        }

        protected void gvCategories_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleCategory") return;
            int categoryId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out categoryId)) return;
            const string sql = "UPDATE dbo.FoodCategories SET IsActive=CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE CategoryID=@ID;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@ID", SqlDbType.Int).Value = categoryId;
                    connection.Open();
                    command.ExecuteNonQuery();
                }
                lblCategoryMessage.Text = "Category visibility updated.";
                BindCategories();
            }
            catch (SqlException)
            {
                lblCategoryMessage.Text = "Could not update category visibility.";
            }
        }

        protected void gvMenu_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int itemId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out itemId)) return;
            if (e.CommandName == "EditItem")
            {
                LoadItemForEdit(itemId);
            }
            else if (e.CommandName == "DeleteItem")
            {
                DeleteItem(itemId);
            }
        }

        private void LoadItemForEdit(int itemId)
        {
            const string sql = "SELECT ItemName, CategoryID, Price, Description, IsAvailable, ImagePath FROM dbo.FoodItems WHERE ItemID=@ID;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@ID", SqlDbType.Int).Value = itemId;
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader(CommandBehavior.SingleRow))
                    {
                        if (!reader.Read()) return;
                        txtItemName.Text = Convert.ToString(reader["ItemName"]);
                        ddlCategory.SelectedValue = Convert.ToString(reader["CategoryID"]);
                        txtPrice.Text = Convert.ToDecimal(reader["Price"]).ToString("0.00", CultureInfo.InvariantCulture);
                        txtDescription.Text = Convert.ToString(reader["Description"]);
                        ddlAvailability.SelectedValue = Convert.ToBoolean(reader["IsAvailable"]) ? "Available" : "Unavailable";
                        string imagePath = reader["ImagePath"] == DBNull.Value ? null : Convert.ToString(reader["ImagePath"]);
                        imgFoodPreview.ImageUrl = ResolveUrl(string.IsNullOrWhiteSpace(imagePath) ? "~/Images/c1.jpg" :
                            (imagePath.StartsWith("~/", StringComparison.Ordinal) ? imagePath : "~/Images/" + imagePath));
                        imgFoodPreview.Visible = true;
                        ViewState["EditingItemID"] = itemId;
                        btnSave.Text = "Update Food Item";
                        lblMessage.Text = "Editing " + Server.HtmlEncode(txtItemName.Text) + ".";
                    }
                }
            }
            catch (SqlException)
            {
                lblMessage.Text = "Could not load that food item.";
            }
        }

        private void DeleteItem(int itemId)
        {
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand("DELETE FROM dbo.FoodItems WHERE ItemID=@ID;", connection))
                {
                    command.Parameters.Add("@ID", SqlDbType.Int).Value = itemId;
                    connection.Open();
                    command.ExecuteNonQuery();
                }
                lblMessage.Text = "Food item deleted.";
                LoadMenuItems();
            }
            catch (SqlException)
            {
                lblMessage.Text = "Could not delete that food item.";
            }
        }
    }
}
