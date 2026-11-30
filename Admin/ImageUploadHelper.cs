using System;
using System.IO;
using System.Web;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    internal static class ImageUploadHelper
    {
        private const int MaxImageBytes = 5 * 1024 * 1024;

        public static string Save(FileUpload upload, string appFolder)
        {
            if (upload == null || !upload.HasFile)
            {
                return null;
            }

            string extension = Path.GetExtension(upload.FileName);
            if (string.IsNullOrEmpty(extension))
            {
                throw new InvalidOperationException("Choose a JPG, PNG, or WebP image.");
            }

            extension = extension.ToLowerInvariant();
            if (extension == ".jpeg") extension = ".jpg";
            if (extension != ".jpg" && extension != ".png" && extension != ".webp")
            {
                throw new InvalidOperationException("Only JPG, PNG, and WebP images are supported.");
            }

            if (upload.PostedFile.ContentLength <= 0 || upload.PostedFile.ContentLength > MaxImageBytes)
            {
                throw new InvalidOperationException("Choose an image smaller than 5 MB.");
            }

            if (!HasValidImageSignature(upload.PostedFile.InputStream, extension))
            {
                throw new InvalidOperationException("The selected file is not a valid image of that type.");
            }

            string fileName = Guid.NewGuid().ToString("N") + extension;
            string physicalFolder = HttpContext.Current.Server.MapPath(appFolder);
            Directory.CreateDirectory(physicalFolder);
            upload.SaveAs(Path.Combine(physicalFolder, fileName));
            return appFolder.TrimEnd('/') + "/" + fileName;
        }

        private static bool HasValidImageSignature(Stream stream, string extension)
        {
            byte[] header = new byte[12];
            long originalPosition = stream.Position;
            int bytesRead = stream.Read(header, 0, header.Length);
            stream.Position = originalPosition;

            if (extension == ".jpg")
                return bytesRead >= 3 && header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF;

            if (extension == ".png")
                return bytesRead >= 8 && header[0] == 0x89 && header[1] == 0x50 &&
                    header[2] == 0x4E && header[3] == 0x47 && header[4] == 0x0D &&
                    header[5] == 0x0A && header[6] == 0x1A && header[7] == 0x0A;

            return extension == ".webp" && bytesRead >= 12 &&
                header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46 &&
                header[8] == 0x57 && header[9] == 0x45 && header[10] == 0x42 && header[11] == 0x50;
        }
    }
}
