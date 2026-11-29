return {
	entry = function(self, args)
		local file = args.hovered
		if file then
			os.execute('git add "' .. file .. '"')
			ya.notify({ title = "Staged: " .. file })
		else
			ya.notify({ title = "No file hovered!" })
		end
	end,
}
