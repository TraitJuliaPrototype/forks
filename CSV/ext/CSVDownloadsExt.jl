module CSVDownloadsExt
# Reading an http(s):// source (forks, W-191): the URL is fetched to a temporary file, then read as a file.
using CSV, Downloads
CSV._download(url::String) = Downloads.download(url)
end
