#!/usr/bin/env nu
let outputs = swaymsg -rt get_tree  | from json | get nodes
let focused_workspace = swaymsg -rt get_workspaces | from json | where focused
let focused_workspace_id = $focused_workspace | get 0.id
let focused_output_name = $focused_workspace | get 0.output
let focused_output = $outputs | where name == $focused_output_name | get 0
let workspaces = $focused_output | get nodes
let focused_workspace = $workspaces | where id == $focused_workspace_id | get 0
let focused_workspace_nodes = ($focused_workspace | get nodes) ++ ($focused_workspace | get floating_nodes)

def get_apps [root, accumulator] {
  mut accumulator = $accumulator
  if "app_id" in $root {
    $accumulator = $accumulator | append {
      app_id: $root.app_id
      name: $root.name
      focused: $root.focused
    }
  }
  let nodes = $root | get nodes
  for node in $nodes {
    $accumulator = get_apps $node $accumulator
  }
  return $accumulator
}

mut accumulator = []
for node in $focused_workspace_nodes {
  $accumulator = get_apps $node $accumulator
}

$accumulator | to json
