#Requires AutoHotkey v2.0

!v::
{
    text := StrReplace(A_Clipboard, "`r", "")
    i := 1
    len := StrLen(text)
    while (i <= len)
    {
        if (SubStr(text, i, 2) = "$$")
        {
            end := InStr(text, "$$", false, i + 2)
            if (end)
            {
                tag := SubStr(text, i + 2, end - (i + 2))
                if (SendTag(tag))
                {
                    i := end + 2
                    continue
                }
                SendText("$$" tag "$$")
                i := end + 2
                continue
            }
        }

        ch := SubStr(text, i, 1)
        SendCharacter(ch)
        i += 1
    }
}

SendCharacter(ch)
{
    if (ch = "`n")
    {
        SendText("`r")
        Sleep(20)
        return
    }

    if (RegExMatch(ch, "^[A-Z]$"))
    {
        SendEvent("+" . StrLower(ch))
        Sleep(20)
        return
    }

    SendText(ch)
    Sleep(20)
}

SendTag(tag)
{
    t := StrUpper(Trim(tag))

    if (t = "ENTER" || t = "RETURN")
    {
        SendText("`r")
        Sleep(20)
        return true
    }

    if (t = "TAB")
    {
        SendText("`t")
        Sleep(20)
        return true
    }

    if (t = "ESC" || t = "ESCAPE")
    {
        Send("{Esc}")
        Sleep(20)
        return true
    }

    parts := StrSplit(t, "+")
    if (parts.Length < 2)
    {
        return false
    }

    mods := ""
    idx := 1
    while (idx < parts.Length)
    {
        part := parts[idx]
        if (part = "CTRL" || part = "CONTROL")
        {
            mods .= "^"
        }
        else if (part = "ALT")
        {
            mods .= "!"
        }
        else if (part = "SHIFT")
        {
            mods .= "+"
        }
        else if (part = "WIN" || part = "WINDOWS")
        {
            mods .= "#"
        }
        else
        {
            return false
        }
        idx += 1
    }

    key := parts[parts.Length]
    sendKey := BuildSendKey(key)
    if (sendKey = "")
    {
        return false
    }

    Send(mods . sendKey)
    Sleep(20)
    return true
}

BuildSendKey(key)
{
    if (key = "")
    {
        return ""
    }

    if (StrLen(key) = 1)
    {
        return StrLower(key)
    }

    if (RegExMatch(key, "^F\d{1,2}$"))
    {
        return "{" . key . "}"
    }

    special := Map(
        "ENTER", "{Enter}",
        "RETURN", "{Enter}",
        "TAB", "{Tab}",
        "ESC", "{Esc}",
        "ESCAPE", "{Esc}",
        "BACKSPACE", "{Backspace}",
        "BS", "{Backspace}",
        "DEL", "{Delete}",
        "DELETE", "{Delete}",
        "HOME", "{Home}",
        "END", "{End}",
        "PGUP", "{PgUp}",
        "PGDN", "{PgDn}",
        "UP", "{Up}",
        "DOWN", "{Down}",
        "LEFT", "{Left}",
        "RIGHT", "{Right}"
    )

    if (special.Has(key))
    {
        return special[key]
    }

    return ""
}
