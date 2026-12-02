-- Folder-specific rules {{{
local mtime_sort = { by = "mtime", reverse = true, dir_first = false }
local default_sort = { by = "natural", reverse = false, dir_first = true }
local sort_rules = {
	dl = mtime_sort,
	cam = mtime_sort,
}

ps.sub("ind-sort", function(opt)
	local rule = sort_rules[cx.active.current.cwd.name] or default_sort
	opt.by, opt.reverse, opt.dir_first = rule.by, rule.reverse, rule.dir_first
	return opt
end)
-- }}}

-- Add file owner and group to Status bar {{{
Status:children_add(function()
	local h = cx.active.current.hovered
	if h == nil or ya.target_family() ~= "unix" then
		return ""
	end

	return ui.Line({
		ui.Span(ya.user_name(h.cha.uid) or tostring(h.cha.uid)):fg(colors.primary),
		":",
		ui.Span(ya.group_name(h.cha.gid) or tostring(h.cha.gid)):fg(colors.primary),
		" ",
	})
end, 500, Status.RIGHT)
-- }}}

-- Symlink {{{
Status:children_add(function(self)
	local h = self._current.hovered
	if h and h.link_to then
		return "  " .. tostring(h.link_to)
	else
		return ""
	end
end, 3300, Status.LEFT)
-- }}}

-- vim: fdm=marker fdl=0
