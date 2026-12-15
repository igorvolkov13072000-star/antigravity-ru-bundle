Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
baseDir = fso.GetParentFolderName(WScript.ScriptFullName)
nodeExe = baseDir & "\.runtime\node\node.exe"
scriptPath = baseDir & "\launch-antigravity.mjs"
args = ""
For Each a In WScript.Arguments
    args = args & " """ & Replace(a, """", """""") & """"
Next
sh.Run """" & nodeExe & """ """ & scriptPath & """" & args, 0, False
