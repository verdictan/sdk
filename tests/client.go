package main

import (
	"context"
	"fmt"
	vd "github.com/verdictan/sdk/go"
	"os"
)

func show(r vd.Response, err error) {
	if err != nil {
		panic(err)
	}
	fmt.Println(r.Status, r.Body)
}

func main() {
	ctx := context.Background()
	api, err := vd.New(os.Args[1], "control")
	if err != nil {
		panic(err)
	}
	gateway, err := vd.New(os.Args[2], "application")
	if err != nil {
		panic(err)
	}
	show(api.Agents(ctx))
	show(api.Gateways(ctx))
	show(api.Teams(ctx))
	show(api.Policies(ctx))
	show(gateway.Models(ctx))
	show(gateway.Chat(ctx, os.Args[3]))
	show(gateway.Responses(ctx, os.Args[3]))
	show(api.Request(ctx, "GET", "agents?limit=1", ""))
}
