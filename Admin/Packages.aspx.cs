using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    public partial class Packages : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindPackageItems();
                LoadPackages();
            }
        }

        private void LoadPackages()
        {
            const string sql = @"SELECT p.PackageID, p.PackageName, p.PricePerPerson AS Price,
                CASE WHEN PackageImagePath IS NULL OR PackageImagePath=N'' THEN N'~/Images/c2.jpg'
                     WHEN PackageImagePath LIKE N'~/%' THEN PackageImagePath
                     ELSE N'~/Images/' + PackageImagePath END AS PackageImageUrl,
                p.MinGuests, p.MaxGuests, CASE WHEN p.IsActive = 1 THEN N'Active' ELSE N'Inactive' END AS Status,
                COALESCE(STUFF((SELECT N', ' + i.ItemName
                    FROM dbo.PackageFoodItems AS pfi
                    INNER JOIN dbo.FoodItems AS i ON i.ItemID=pfi.ItemID
                    WHERE pfi.PackageID=p.PackageID
                    ORDER BY i.ItemName FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, N''), N'No food items selected') AS IncludedItems
                FROM dbo.Packages AS p ORDER BY p.PackageName, p.PackageID;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
                {
                    DataTable packages = new DataTable();
                    adapter.Fill(packages);
                    gvPackages.DataSource = packages;
                    gvPackages.DataBind();
                }
            }
            catch (SqlException)
            {
                gvPackages.DataSource = null;
                gvPackages.DataBind();
                lblMessage.Text = "Package data is unavailable. Check that LocalDB is running and the database setup script has been applied.";
            }
            catch (InvalidOperationException)
            {
                gvPackages.DataSource = null;
                gvPackages.DataBind();
                lblMessage.Text = "Package storage is not configured.";
            }
        }

        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString; }
        }

        private void BindPackageItems()
        {
            const string sql = @"SELECT i.ItemID, i.ItemName + N' (' + c.CategoryName + N')' AS DisplayName
                FROM dbo.FoodItems AS i
                INNER JOIN dbo.FoodCategories AS c ON c.CategoryID=i.CategoryID
                WHERE i.IsAvailable=1 AND c.IsActive=1
                ORDER BY c.CategoryName, i.ItemName;";
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
            {
                DataTable items = new DataTable();
                adapter.Fill(items);
                cblPackageItems.DataSource = items;
                cblPackageItems.DataTextField = "DisplayName";
                cblPackageItems.DataValueField = "ItemID";
                cblPackageItems.DataBind();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string packageName = txtPackageName.Text.Trim();
            string description = txtDescription.Text.Trim();
            decimal price;
            int minimumGuests;
            int maximumGuests;
            List<int> selectedItemIds = new List<int>();
            foreach (ListItem item in cblPackageItems.Items)
            {
                int itemId;
                if (item.Selected && int.TryParse(item.Value, out itemId))
                    selectedItemIds.Add(itemId);
            }
            if (packageName.Length == 0 || packageName.Length > 120 || description.Length == 0 || description.Length > 1000 ||
                !decimal.TryParse(txtPrice.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out price) || price <= 0 ||
                !int.TryParse(txtMinGuests.Text.Trim(), out minimumGuests) || minimumGuests <= 0 ||
                !int.TryParse(txtMaxGuests.Text.Trim(), out maximumGuests) || maximumGuests < minimumGuests || selectedItemIds.Count == 0)
            {
                lblMessage.Text = "Enter package details, a valid guest range, and select at least one food item.";
                return;
            }

            int packageId;
            bool editing = int.TryParse(hfPackageId.Value, out packageId);
            string imagePath;
            try
            {
                imagePath = ImageUploadHelper.Save(filePackageImage, "~/Uploads/PackageImages");
            }
            catch (InvalidOperationException ex)
            {
                lblMessage.Text = ex.Message;
                return;
            }

            string sql = editing
                ? @"UPDATE dbo.Packages SET PackageName=@Name, Description=@Description,
                    PricePerPerson=@Price, MinGuests=@MinGuests, MaxGuests=@MaxGuests,
                    IsActive=@IsActive, PackageImagePath=COALESCE(@ImagePath, PackageImagePath) WHERE PackageID=@PackageID;
                    IF @@ROWCOUNT=0 SELECT CAST(0 AS INT) ELSE SELECT @PackageID;"
                : @"INSERT INTO dbo.Packages (PackageName, Description, PricePerPerson, MinGuests, MaxGuests, IsActive, PackageImagePath)
                    VALUES (@Name, @Description, @Price, @MinGuests, @MaxGuests, @IsActive, @ImagePath);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@Name", SqlDbType.NVarChar, 120).Value = packageName;
                    command.Parameters.Add("@Description", SqlDbType.NVarChar, 1000).Value = description;
                    SqlParameter priceParameter = command.Parameters.Add("@Price", SqlDbType.Decimal);
                    priceParameter.Precision = 10;
                    priceParameter.Scale = 2;
                    priceParameter.Value = price;
                    command.Parameters.Add("@MinGuests", SqlDbType.Int).Value = minimumGuests;
                    command.Parameters.Add("@MaxGuests", SqlDbType.Int).Value = maximumGuests;
                    command.Parameters.Add("@IsActive", SqlDbType.Bit).Value = ddlStatus.SelectedValue == "Active";
                    command.Parameters.Add("@ImagePath", SqlDbType.NVarChar, 260).Value = (object)imagePath ?? DBNull.Value;
                    command.Parameters.Add("@PackageID", SqlDbType.Int).Value = editing ? (object)packageId : DBNull.Value;
                    connection.Open();
                    using (SqlTransaction transaction = connection.BeginTransaction())
                    {
                        command.Transaction = transaction;
                        try
                        {
                            int savedPackageId = Convert.ToInt32(command.ExecuteScalar());
                            if (savedPackageId == 0)
                            {
                                transaction.Rollback();
                                lblMessage.Text = "That package no longer exists.";
                                return;
                            }

                            using (SqlCommand clearItems = new SqlCommand("DELETE FROM dbo.PackageFoodItems WHERE PackageID=@PackageID;", connection, transaction))
                            {
                                clearItems.Parameters.Add("@PackageID", SqlDbType.Int).Value = savedPackageId;
                                clearItems.ExecuteNonQuery();
                            }

                            foreach (int itemId in selectedItemIds)
                            {
                                using (SqlCommand addItem = new SqlCommand("INSERT INTO dbo.PackageFoodItems (PackageID, ItemID) VALUES (@PackageID, @ItemID);", connection, transaction))
                                {
                                    addItem.Parameters.Add("@PackageID", SqlDbType.Int).Value = savedPackageId;
                                    addItem.Parameters.Add("@ItemID", SqlDbType.Int).Value = itemId;
                                    addItem.ExecuteNonQuery();
                                }
                            }

                            transaction.Commit();
                            lblMessage.Text = editing ? "Package and included dishes updated." : "Package and included dishes added.";
                            ClearForm();
                        }
                        catch
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (SqlException)
            {
                lblMessage.Text = "The package could not be saved. Check that the database is available.";
            }
            catch (InvalidOperationException)
            {
                lblMessage.Text = "Package storage is not configured.";
            }

            LoadPackages();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            lblMessage.Text = "";
        }

        private void ClearForm()
        {
            txtPackageName.Text = "";
            txtPrice.Text = "";
            txtMinGuests.Text = "";
            txtMaxGuests.Text = "";
            txtDescription.Text = "";
            ddlStatus.SelectedValue = "Active";
            foreach (ListItem item in cblPackageItems.Items)
                item.Selected = false;
            imgPackagePreview.ImageUrl = "";
            imgPackagePreview.Visible = false;
            hfPackageId.Value = "";
            btnSave.Text = "Add Package";
        }

        protected void gvPackages_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int packageId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out packageId))
            {
                lblMessage.Text = "Invalid package ID.";
                return;
            }

            if (e.CommandName == "EditPackage")
            {
                LoadPackageForEdit(packageId);
            }
            else if (e.CommandName == "DeletePackage")
            {
                DeletePackage(packageId);
            }
        }

        private void LoadPackageForEdit(int packageId)
        {
            const string sql = @"SELECT PackageName, Description, PricePerPerson, MinGuests, MaxGuests, IsActive, PackageImagePath
                FROM dbo.Packages WHERE PackageID=@PackageID;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@PackageID", SqlDbType.Int).Value = packageId;
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            lblMessage.Text = "That package no longer exists.";
                            return;
                        }
                        txtPackageName.Text = reader["PackageName"].ToString();
                        txtDescription.Text = reader["Description"].ToString();
                        txtPrice.Text = Convert.ToDecimal(reader["PricePerPerson"]).ToString(CultureInfo.InvariantCulture);
                        txtMinGuests.Text = reader["MinGuests"].ToString();
                        txtMaxGuests.Text = reader["MaxGuests"].ToString();
                        ddlStatus.SelectedValue = Convert.ToBoolean(reader["IsActive"]) ? "Active" : "Inactive";
                        string imagePath = reader["PackageImagePath"] == DBNull.Value ? null : Convert.ToString(reader["PackageImagePath"]);
                        imgPackagePreview.ImageUrl = ResolveUrl(string.IsNullOrWhiteSpace(imagePath) ? "~/Images/c2.jpg" :
                            (imagePath.StartsWith("~/", StringComparison.Ordinal) ? imagePath : "~/Images/" + imagePath));
                        imgPackagePreview.Visible = true;
                    }
                    foreach (ListItem item in cblPackageItems.Items)
                        item.Selected = false;
                    using (SqlCommand selectedItems = new SqlCommand("SELECT ItemID FROM dbo.PackageFoodItems WHERE PackageID=@PackageID;", connection))
                    {
                        selectedItems.Parameters.Add("@PackageID", SqlDbType.Int).Value = packageId;
                        using (SqlDataReader selectedReader = selectedItems.ExecuteReader())
                        {
                            while (selectedReader.Read())
                            {
                                ListItem selected = cblPackageItems.Items.FindByValue(Convert.ToString(selectedReader["ItemID"]));
                                if (selected != null) selected.Selected = true;
                            }
                        }
                    }
                    hfPackageId.Value = packageId.ToString(CultureInfo.InvariantCulture);
                    btnSave.Text = "Update Package";
                    lblMessage.Text = "Edit the package details and save.";
                }
            }
            catch (SqlException)
            {
                lblMessage.Text = "The package could not be loaded.";
            }
            LoadPackages();
        }

        private void DeletePackage(int packageId)
        {
            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand("DELETE FROM dbo.Packages WHERE PackageID=@PackageID;", connection))
                {
                    command.Parameters.Add("@PackageID", SqlDbType.Int).Value = packageId;
                    connection.Open();
                    lblMessage.Text = command.ExecuteNonQuery() == 0 ? "That package no longer exists." : "Package deleted.";
                }
            }
            catch (SqlException)
            {
                lblMessage.Text = "The package could not be deleted. Check that the database is available.";
            }
            LoadPackages();
        }
    }
}
