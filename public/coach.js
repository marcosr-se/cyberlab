"use strict";
// Reads what is on the terminal and says, in plain words, where you are and what an error means.
const SHELL = /^([\w-]+)@([\w-]+):([^$#]*)[$#] ?(.*)$/, PWSH = /^PS ([^>]*)> ?(.*)$/;
const ERRORS = [
  [/command not found|is not recognized as a name of a cmdlet/, "The shell does not know that command. Check the spelling: small letters, and a space after the name."],
  [/No such file or directory|cannot access|does not exist|Could not find file|Cannot find path/, "Nothing has that name there. Look at the folder you are in, and check the spelling and the capital letters."],
  [/Permission denied|Operation not permitted|not allowed to|you must be root/i, "Your user may not do that. Sometimes that is the lesson: who may do it?"],
  [/Is a directory/, "That is a folder, not a file. You can go into it, or list what is inside."],
  [/Not a directory/, "That is a file, not a folder."],
  [/missing operand|missing argument|Usage:|usage:|Try '.*--help'/, "The command needs something else after it, or one of its options is not right. Compare it with the example in the lesson."],
  [/syntax error|unexpected (?:token|EOF)/, "Something is not closed or not in its place: a quote, a bracket, or a word such as done."],
  [/Connection refused/, "The machine is there, but nothing is listening on that port."],
  [/Could not resolve host|Name or service not known/, "No machine has that name. Check the spelling."],
  [/^Traceback/, "Your Python program stopped. The last line says why, and the line above it says where."],
];

// `lines` is the visible text, `cursor` the line where the cursor is, `full` is true for programs that take the whole screen.
function coach(lines, cursor, full, quietFor = 0) {
  if (full) return lines[0]?.includes("GNU nano")
    ? { tone: "tip", text: "You are in the editor nano. Save with Control+O and Enter. Leave with Control+X." }
    : { tone: "tip", text: "You are inside a reader. The arrows move, and q takes you back." };
  const line = lines[cursor] ?? "", shell = line.match(SHELL), pwsh = line.match(PWSH);
  if (shell || pwsh) {
    const place = shell ? { user: shell[1], machine: shell[2], folder: shell[3] } : { user: "PowerShell", folder: pwsh[1] };
    if ((shell?.[4] ?? pwsh[2]).trim()) return { tone: "place", ...place, typing: true };
    for (let i = cursor - 1; i >= 0 && !SHELL.test(lines[i]) && !PWSH.test(lines[i]); i--) {
      const found = ERRORS.find(([re]) => re.test(lines[i]));
      // Only what a program says about itself ("cat: …"): the same words inside a file are not an error of yours.
      if (found && /^(-?\w[\w.+-]*: |Traceback|Usage|usage|curl: |.*is not recognized|.*Could not find file|.*Cannot find path)/.test(lines[i])) return { tone: "error", text: found[1], ...place };
    }
    return { tone: "place", ...place };
  }
  if (/^>>> /.test(line + " ")) return { tone: "tip", text: "You are inside Python. Type exit() to go back to the shell." };
  if (/^> ?/.test(line)) return { tone: "tip", text: "The shell is waiting for the rest of the command, perhaps a closing quote. Finish it, or press Stop." };
  if (/^\[sudo\] password/.test(line)) return { tone: "tip", text: "sudo asks for a password because this command is not on your list. You do not have one here: press Stop." };
  if (/password.*: ?$/i.test(line)) return { tone: "tip", text: "Type the password and press Enter. Nothing shows on the screen while you type it: that is normal." };
  if (quietFor > 5000) return { tone: "tip", text: "Still working, or waiting for you. If you do not want to wait, press Stop." };
  return { tone: "busy" };
}
