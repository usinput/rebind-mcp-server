// the observe_* tools' plain answers when Remote Control refuses an observe.*
// command for a reason the user fixes, not the agent.

import { ServerError } from "@rebind.gg/client-ts";

/** the text to show for a refusal the user must fix, or null for any other
 *  error; `command` is the observe.* command, since read came later */
export function observeRefusal(e: unknown, command?: string): string | null {
  if (!(e instanceof ServerError)) return null;
  const read = command === "read";
  switch (e.code) {
    case "disabled":
      return `Allow observation is off in Remote Control's Options on the computer running Rebind. Ask the user to turn it on if they want to be recorded; while it is on, a connected program can record every key they press and their screen. Do not record any other way, run_lua included. Until they answer, do not learn the task from screenshots; if they decline, work from their description and say which steps are unverified.${command === "start" ? " Call observe_start again once they turn it on." : ""}`;
    case "unknown_command":
      if (read)
        return "This Remote Control cannot read a recorded file as data: it is older than 0.9.0. Ask the user to update the Remote Control package, and use observe_frame for now.";
      return "This Remote Control has no observe commands: it is older than 0.5.0. Ask the user to update the Remote Control package.";
    case "unavailable":
      if (read)
        return "This Rebind cannot read a recorded file as data: it is older than 3.23.0. Ask the user to update Rebind, and use observe_frame for now.";
      return "This Rebind cannot record observations: it is older than 3.15.0. Ask the user to update Rebind.";
    default:
      return null;
  }
}
