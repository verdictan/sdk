verdictan_client <- function(base, token) {
  stopifnot(is.character(base), length(base) == 1L, !is.na(base),
            grepl("^https?://[^/@?#[:space:]]+(/v1)?/?$", base),
            is.character(token), length(token) == 1L, !is.na(token),
            !grepl("[^!-~]", token), nzchar(token))
  prefix <- paste0(sub("(/v1)?/?$", "", base), "/v1/")
  force(token)
  request <- function(method, path, body = NULL) {
    stopifnot(grepl("^[A-Z]+$", method))
    handle <- curl::new_handle(followlocation = FALSE, timeout = 60)
    headers <- c(Authorization = paste("Bearer", token), Accept = "application/json")
    if (!is.null(body)) {
      headers["Content-Type"] <- "application/json"
      curl::handle_setopt(handle, postfields = charToRaw(enc2utf8(body)))
    }
    curl::handle_setheaders(handle, .list = headers)
    curl::handle_setopt(handle, customrequest = method)
    result <- curl::curl_fetch_memory(paste0(prefix, path), handle)
    list(status = result$status_code, body = rawToChar(result$content))
  }
  list(
    agents = function() request("GET", "agents"),
    gateways = function() request("GET", "gateways"),
    teams = function() request("GET", "teams"),
    policies = function() request("GET", "policies"),
    models = function() request("GET", "models"),
    chat = function(body) request("POST", "chat/completions", body),
    responses = function(body) request("POST", "responses", body),
    request = request
  )
}
