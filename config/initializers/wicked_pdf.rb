if File.exist? "/usr/bin/wkhtmltopdf"
  wk_path = "/usr/bin/wkhtmltopdf"
elsif File.exist? "/usr/local/bin/wkhtmltopdf"
  wk_path = "/usr/local/bin/wkhtmltopdf"
else
  wk_path = "/usr/local/bin/wkhtmltopdf"
end

WickedPdf.config = {
  #:wkhtmltopdf => '/usr/local/bin/wkhtmltopdf',
  #:layout => "pdf.html",
  :exe_path => wk_path
}
