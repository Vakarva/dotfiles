local terminal = "com.superlogical.terminal"

-- True when nvim or fzf is in the foreground job of the tty that process $0 is
-- on. Rex's `foreground` names a single process, so it misses fzf started by a
-- zsh widget (fzf-tab) or sitting at the end of a pipe.
local check = [[ps -o stat=,comm= -t "$(ps -o tty= -p "$0")" | grep -qE '^[^ ]*\+[^ ]* +(.*/)?(nvim|fzf)$']]

local function wants_key()
	local process = rex.block.call(terminal, "process", {})
	local pid = process and process.child and process.child.pid
	local ps = pid and rex.exec({ "sh", "-c", check, tostring(pid) })
	return ps and ps.ok
end

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("ctrl+" .. key, function()
		if wants_key() then
			return false
		end
		local _, err = rex.session.focus_direction({ direction = direction })
		if err then
			error(err)
		end
		return true
	end)
end
