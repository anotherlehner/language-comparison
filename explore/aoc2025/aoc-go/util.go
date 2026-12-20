package main

import (
	"errors"
	"log"
	"os"
)

func fatal(err error, optionalMsg ...string) {
	if len(optionalMsg) > 0 {
		log.Fatalf("FATAL: %s: %v\n", optionalMsg[0], err)
	} else {
		log.Fatalf("FATAL: %v\n", err)
	}
	os.Exit(1)
}

func assert(condition bool, optionalMsg ...string) {
	if !condition {
		fatal(errors.New("assert condition failed"), optionalMsg...)
	}
}

func assertOk(err error, optionalMsg ...string) {
	if err != nil {
		fatal(err, optionalMsg...)
	}
}
