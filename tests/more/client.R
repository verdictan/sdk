library(verdictan)
args <- commandArgs(trailingOnly = TRUE)
api <- verdictan_client(args[1], "control")
gateway <- verdictan_client(args[2], "application")
for (r in list(api$agents(), api$gateways(), api$teams(), api$policies(),
               gateway$models(), gateway$chat(args[3]), gateway$responses(args[3]),
               api$request("GET", "agents?limit=1"))) {
  cat(r$status, " ", r$body, "\n", sep = "")
}
