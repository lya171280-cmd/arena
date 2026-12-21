# Global signal bus (autoload: BRSignals).
extends Node

signal callout(text: String)
signal sfx_requested(sfx_name: String, pos: Vector3)
signal announcer_requested(line: String)
signal match_event(what: String)
