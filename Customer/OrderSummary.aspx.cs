using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class OrderSummary : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int packageId;
                if (!int.TryParse(Request.QueryString["packageId"], out packageId))
                {
                    Response.Redirect("Packages.aspx");
                    return;
                }

                if (Session["CustomerUserID"] == null)
                {
                    Session["PendingPackageID"] = packageId;
                    Response.Redirect("CustomerLogin.aspx?required=1");
                    return;
                }

                const string sql = @"SELECT p.PackageID, p.PackageName, p.Description, p.PricePerPerson, p.MinGuests, p.MaxGuests,
                    CASE WHEN p.PackageImagePath IS NULL OR p.PackageImagePath=N'' THEN N'~/Images/c2.jpg'
                         WHEN p.PackageImagePath LIKE N'~/%' THEN p.PackageImagePath
                         ELSE N'~/Images/' + p.PackageImagePath END AS PackageImageUrl,
                    COALESCE(STUFF((SELECT N', ' + i.ItemName
                        FROM dbo.PackageFoodItems AS pfi
                        INNER JOIN dbo.FoodItems AS i ON i.ItemID=pfi.ItemID
                        WHERE pfi.PackageID=p.PackageID
                        ORDER BY i.ItemName FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, N''), N'Menu details available on request') AS IncludedItems
                    FROM dbo.Packages AS p WHERE p.PackageID=@PackageID AND p.IsActive=1;";
                try
                {
                    using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                    using (SqlCommand command = new SqlCommand(sql, connection))
                    {
                        command.Parameters.Add("@PackageID", System.Data.SqlDbType.Int).Value = packageId;
                        connection.Open();
                        using (SqlDataReader reader = command.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                Response.Redirect("Packages.aspx");
                                return;
                            }

                            string packageName = Convert.ToString(reader["PackageName"]);
                            string packageImageUrl = Convert.ToString(reader["PackageImageUrl"]);
                            string description = Convert.ToString(reader["Description"]);
                            string includedItems = Convert.ToString(reader["IncludedItems"]);
                            decimal price = Convert.ToDecimal(reader["PricePerPerson"]);
                            int minGuests = Convert.ToInt32(reader["MinGuests"]);
                            int maxGuests = Convert.ToInt32(reader["MaxGuests"]);
                            Session["PackageID"] = packageId;
                            Session["PackageName"] = packageName;
                            Session["PackagePrice"] = price;
                            Session["PackageMinGuests"] = minGuests;
                            Session["PackageMaxGuests"] = maxGuests;
                            Session["PackageItemsSnapshot"] = includedItems;
                            Session.Remove("IsCustomMenu");
                            Session.Remove("CustomMenuItems");

                            lblPackageName.Text = Server.HtmlEncode(packageName);
                            imgPackage.ImageUrl = ResolveUrl(packageImageUrl);
                            imgPackage.AlternateText = packageName + " package";
                            lblPackageDescription.Text = Server.HtmlEncode(description);
                            lblPackageItems.Text = Server.HtmlEncode(includedItems);
                            lblPackagePrice.Text = price.ToString("N2", CultureInfo.InvariantCulture);
                            lblGuestRange.Text = "For " + minGuests + "\u2013" + maxGuests + " guests";
                        }
                    }
                }
                catch (SqlException)
                {
                    Response.Redirect("Packages.aspx");
                }
            }
        }
    }
}
