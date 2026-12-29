@val external argv: array<string> = "process.argv"
@val external log: (int, string) => unit = "console.log"
let run = async () => {
  let api = Verdictan.make(argv[2], "control")
  let gateway = Verdictan.make(argv[3], "application")
  let results = [
    await Verdictan.agents(api), await Verdictan.gateways(api), await Verdictan.teams(api),
    await Verdictan.policies(api), await Verdictan.models(gateway),
    await Verdictan.chat(gateway, argv[4]), await Verdictan.responses(gateway, argv[4]),
    await Verdictan.request(api, "GET", "agents?limit=1", ()),
  ]
  results->Js.Array2.forEach(r => log(r.status, r.body))
}
let _ = run()
