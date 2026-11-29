--- @since 26.1.22
-- Decrypt password-protected PDF(s) in place with qpdf.
-- Equivalent of ranger's `map dp console -p22 shell qpdf --password= --decrypt %f ...`

-- Selected files, or the hovered one if nothing is selected.
local selected_or_hovered = ya.sync(function()
	local tab, paths = cx.active, {}
	for _, u in pairs(tab.selected) do
		paths[#paths + 1] = tostring(u)
	end
	if #paths == 0 and tab.current.hovered then
		paths[1] = tostring(tab.current.hovered.url)
	end
	return paths
end)

local function notify(content, level)
	ya.notify { title = "Decrypt PDF", content = content, level = level, timeout = 5 }
end

local function basename(path) return path:match("([^/]+)$") or path end

local function entry()
	local paths = selected_or_hovered()
	if #paths == 0 then
		return notify("No file selected", "warn")
	end

	local pdfs, skipped = {}, 0
	for _, p in ipairs(paths) do
		if p:lower():match("%.pdf$") then
			pdfs[#pdfs + 1] = p
		else
			skipped = skipped + 1
		end
	end
	if #pdfs == 0 then
		return notify("No PDF file selected", "warn")
	end

	local pw, event = ya.input {
		title = "PDF password:",
		obscure = true,
		pos = { "center", w = 50 },
	}
	if event ~= 1 then
		return -- cancelled
	end

	local ok, errs = 0, {}
	for _, path in ipairs(pdfs) do
		local tmp = path .. ".decrypted"
		local out, err = Command("qpdf")
			:arg { "--password=" .. pw, "--decrypt", path, tmp }
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:output()

		if not out then
			errs[#errs + 1] = string.format("%s: failed to run qpdf (%s)", basename(path), err)
		elseif out.status.code == 0 or out.status.code == 3 then
			-- 3 = qpdf completed with warnings; output is still written
			local moved, merr = os.rename(tmp, path)
			if moved then
				ok = ok + 1
			else
				os.remove(tmp)
				errs[#errs + 1] = string.format("%s: %s", basename(path), merr)
			end
		else
			os.remove(tmp)
			local msg = (out.stderr or ""):match("[^\r\n]+") or ("exit " .. tostring(out.status.code))
			-- qpdf prefixes its messages with `qpdf: <full path>: `, which we already show
			msg = msg:gsub("^qpdf:%s*", "")
			if msg:sub(1, #path + 1) == path .. ":" then
				msg = msg:sub(#path + 2):gsub("^%s*", "")
			end
			errs[#errs + 1] = string.format("%s: %s", basename(path), msg)
		end
	end

	local suffix = skipped > 0 and string.format(" (%d non-PDF skipped)", skipped) or ""
	if #errs == 0 then
		notify(string.format("Decrypted %d file(s)%s", ok, suffix), "info")
	else
		notify(string.format("Decrypted %d, failed %d%s\n%s", ok, #errs, suffix, table.concat(errs, "\n")), "error")
	end
end

return { entry = entry }
