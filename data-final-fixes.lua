--- data-final-fixes.lua

local debug_errors = false

--- Adds and/or removes a technology as a prerequisite
--- @param tech string
--- @param new_prereq string? if provided, will be added to tech
--- @param old_prereq string? if provided, will be removed from tech
function adjust_prerequisites(tech, new_prereq, old_prereq)
    if data.raw.technology[tech] and data.raw.technology[tech].prerequisites then
        local prereqs = data.raw.technology[tech].prerequisites or {}
        if old_prereq and data.raw.technology[old_prereq] then
            local found = false
            for i,prereq in pairs(prereqs) do
                if prereq == old_prereq then table.remove(prereqs, i); found = true end
            end
            if debug_errors and not found then error("incorrect technology assumption: "..old_prereq) end
        end
        if new_prereq and data.raw.technology[new_prereq] then
            table.insert(prereqs, new_prereq)
            data.raw.technology[tech].prerequisites = remove_duplicates(prereqs)
        end
    elseif debug_errors then
        error("invalid target technology: "..tech)
    end
end

--- Changes where a recipe gets unlocked
--- @param recipe string
--- @param new_tech string? if provided, recipe will be added to this technology
--- @param old_tech string? if provided, recipe will be removed from this technology; if old_tech and new_tech are the same, the recipe will only be reordered (it won't be added if it wasn't already present)
--- @param index int? if provided, recipe will be inserted into this index
function add_unlock(recipe, new_tech, old_tech, index)
    local added = false
    if data.raw.recipe[recipe] and (data.raw.technology[new_tech] or data.raw.technology[old_tech]) then
        if new_tech and not data.raw.technology[new_tech] then return end
        if old_tech and not data.raw.technology[old_tech] then return end
        local found = false
        if old_tech and data.raw.technology[old_tech] and data.raw.technology[old_tech].effects then
            for i,effect in pairs(data.raw.technology[old_tech].effects) do
                if effect.type == "unlock-recipe" and effect.recipe == recipe then
                    table.remove(data.raw.technology[old_tech].effects, i)
                    found = true
                end
            end
            if debug_errors and not found then error("incorrect recipe assumption: "..recipe) end
        end
        if not old_tech then found = true end
        if found and new_tech and data.raw.technology[new_tech] and data.raw.technology[new_tech].effects and not (new_tech == old_tech and not found) then
            if index then
                table.insert( data.raw.technology[new_tech].effects, index, {type = "unlock-recipe", recipe = recipe} )
                added = true
            else
                table.insert( data.raw.technology[new_tech].effects, {type = "unlock-recipe", recipe = recipe} )
                added = true
            end
        end
    elseif debug_errors then
        error("invalid recipe or technology: "..(recipe or "")..", "..(new_tech or "").."/"..(old_tech or ""))
    end
    return added
end

--- Removes duplicate values from a table
--- @param input table
--- @return table
function remove_duplicates(input)
    local output = {}
    local hash = {}
    for _,v in ipairs(input) do
        if (not hash[v]) then
            output[#output+1] = v
            hash[v] = true
        end
    end
    return output
end

technology_adjustments = settings.startup["pysimple-tech-tree"].value
if mods["PyBlock"] or mods["pystellarexpedition"] then technology_adjustments = "1" end

if technology_adjustments == "3" then -- if "yes (enemies disabled)" option is selected for "technology adjustments"
    -- repositions military technologies deeper in the tech tree
    local military_groups = {
        ["py1_science"] = {
            ingredients = {{"automation-science-pack", 2}, {"py-science-pack-1", 1}},
            techs = {"military", "military-2", "stone-wall", "gate"}
        },
        ["military_science"] = {
            ingredients = {{"automation-science-pack", 3}, {"py-science-pack-1", 2}, {"logistic-science-pack", 1}, {"military-science-pack", 1}},
            techs = {"physical-projectile-damage-1", "weapon-shooting-speed-1", "physical-projectile-damage-2", "weapon-shooting-speed-2", "stronger-explosives-1", "gun-turret"}
        }
    }
    for _,group in pairs(military_groups) do
        for _,tech in pairs(group.techs) do
            if data.raw.technology[tech] then
                data.raw.technology[tech].unit.ingredients = group.ingredients
            end
        end
    end
    if data.raw.technology["physical-projectile-damage-2"] and data.raw.technology["physical-projectile-damage-2"].unit.count <240 then data.raw.technology["physical-projectile-damage-2"].unit.count = 240 end
    if data.raw.technology["weapon-shooting-speed-2"] and data.raw.technology["weapon-shooting-speed-2"].unit.count < 240 then data.raw.technology["weapon-shooting-speed-2"].unit.count = 240 end
    if data.raw.technology["stronger-explosives-1"] and data.raw.technology["stronger-explosives-1"].unit.count < 240 then data.raw.technology["stronger-explosives-1"].unit.count = 240 end
    adjust_prerequisites("military", "py-science-pack-1", "solder-mk01")
    adjust_prerequisites("py-asphalt", "gate", "py-science-pack-1")
    adjust_prerequisites("stone-wall", "py-science-pack-1")
    adjust_prerequisites("gun-turret", "military-science-pack")
    adjust_prerequisites("heavy-armor", nil, "military")
    adjust_prerequisites("physical-projectile-damage-1", "military-science-pack", "military")
    adjust_prerequisites("weapon-shooting-speed-1", "military-science-pack", "military")
    adjust_prerequisites("stronger-explosives-1", "military-science-pack", "military-2")
    adjust_prerequisites("military-science-pack", "py-asphalt-mk02", "logistic-science-pack")
    -- Note: While turrets are available very early, ammo cannot be made until after lead processing

    if mods["blueprint-shotgun"] then
        if data.raw.technology["blueprint-shotgun"] then table.insert( data.raw.technology["blueprint-shotgun"].effects, {type = "unlock-recipe", recipe = "shotgun"} ) end
        adjust_prerequisites("blueprint-shotgun", "electronics", "military")
        adjust_prerequisites("blueprint-shotgun-upgrade-1", "logistics")
        adjust_prerequisites("blueprint-shotgun-upgrade-2", "military-2", "logistic-science-pack")
        if data.raw.technology["blueprint-shotgun-upgrade-2"] then data.raw.technology["blueprint-shotgun-upgrade-2"].unit.ingredients = {{"automation-science-pack", 2}, {"py-science-pack-1", 1}} end
    end
end

if technology_adjustments ~= "1" then -- if either "yes" option is selected for "technology adjustments"
    -- repositions technologies (automation science stage)
    adjust_prerequisites("coal-processing-1", "automation")
    adjust_prerequisites("soil-washing", "steel-processing")
    adjust_prerequisites("fluid-pressurization", "ceramic")
    adjust_prerequisites("fluid-pressurization", "wood-processing", "steel-processing")
    adjust_prerequisites("moss-mk01", "mining-with-fluid", "botany-mk01")
    adjust_prerequisites("moss-mk01", "soil-washing", "concrete")
    adjust_prerequisites("wood-processing", "botany-mk01")
    adjust_prerequisites("solder-mk01", "tar-processing")
    adjust_prerequisites("kerogen", "glass", "steel-processing")
    adjust_prerequisites("syngas", "acetylene", "electronics")
    adjust_prerequisites("electrolysis", "alloys-mk01", "electronics")
    adjust_prerequisites("basic-substrate", "xenobiology", "electronics")
    adjust_prerequisites("land-animals-mk01", "xenobiology", "alloys-mk01")
    adjust_prerequisites("vrauks", "land-animals-mk01", "xenobiology")
    adjust_prerequisites("vrauks", "fluid-handling")
    adjust_prerequisites("fluid-handling", "py-storage-tanks", "electronics")

    -- repositions recipe unlocks
    add_unlock("extract-limestone-01", "steel-processing", "coal-processing-1", 1)
    add_unlock("coke-co2", "mining-with-fluid", "coal-processing-1")
    add_unlock("tinned-cable", "moondrop", "mining-with-fluid", 1)
    add_unlock("slacked-lime-void", "acetylene", "fluid-processing-machines-1")
    add_unlock("zinc-plate-1", "solder-mk01", "electronics", 1)
    add_unlock("methanal", "moondrop", "electronics")
    add_unlock("cellulose-00", "wood-processing", "electronics")
    add_unlock("graphite", "fluid-pressurization", "electronics")
    add_unlock("vacuum-tube", "fluid-pressurization", "electronics")
    add_unlock("saline-water", "fluid-pressurization", "electronics")
    add_unlock("gravel-saline-water", "fluid-pressurization", "crusher")
    add_unlock("pressured-air", "hot-air-mk01", "fluid-pressurization", 1)
    add_unlock("pressured-water", "hot-air-mk01", "fluid-pressurization", 2)
    if technology_adjustments == "2" then add_unlock("saline-water", "fluid-processing-machines-1") end
    add_unlock("nuclear-sample", "uranium-processing", "chemical-science-pack")
    add_unlock("bio-oil-2", "bioprocessing", "light-oil-mk02")
    add_unlock("resorcinol", "collagen", "epoxy")
    add_unlock("sodium-chlorate", "additives", "salts")

    -- more repositioning (second science stage and later)
    adjust_prerequisites("nexelit-mk01", "py-science-pack-1")
    adjust_prerequisites("nexelit-mk01", nil, "lead-mk01")
    adjust_prerequisites("nexelit-mk01", nil, "titanium-mk01")
    adjust_prerequisites("lead-mk02", "lead-mk01")
    adjust_prerequisites("titanium-mk02", "titanium-mk01")
    adjust_prerequisites("compost", "mycology-mk01", "py-science-pack-1")
    adjust_prerequisites("microbiology-mk01", "compost")
    adjust_prerequisites("oil-machines-mk01", "automation-2", "intermetallics-mk01")
    adjust_prerequisites("machine-components-mk01", nil, "automation-2")
    adjust_prerequisites("construction-robotics", nil, "water-animals-mk01")
    adjust_prerequisites("molecular-decohesion", nil, "water-animals-mk01")
    adjust_prerequisites("nonrenewable-mk01", "energy-1", "machine-components-mk01")
    adjust_prerequisites("collagen", nil, "epoxy")
    adjust_prerequisites("aerogel", "collagen", "epoxy")
    adjust_prerequisites("vanadium-processing-2", "additives", "chemical-science-pack")
    adjust_prerequisites("fertilizer-mk01", "logistic-science-pack")
    if data.raw.technology["fertilizer-mk01"] then data.raw.technology["fertilizer-mk01"].unit.ingredients = {{"automation-science-pack", 3}, {"py-science-pack-1", 2}, {"logistic-science-pack", 1}} end
    adjust_prerequisites("night-vision-equipment", nil, "py-science-pack-2")
    if data.raw.technology["night-vision-equipment"] then data.raw.technology["night-vision-equipment"].unit.ingredients = {{"automation-science-pack", 2}, {"py-science-pack-1", 1}} end

    adjust_prerequisites("elevated-rail", "logistic-science-pack")
    if mods["blueprint-shotgun"] and technology_adjustments == "2" then
        if data.raw.technology["blueprint-shotgun"] then table.insert( data.raw.technology["blueprint-shotgun"].effects, {type = "unlock-recipe", recipe = "shotgun"} ) end
        adjust_prerequisites("blueprint-shotgun", "electronics", "military")
        adjust_prerequisites("blueprint-shotgun-upgrade-1", "military")
        adjust_prerequisites("blueprint-shotgun-upgrade-2", "military-2", "logistic-science-pack")
        if data.raw.technology["blueprint-shotgun-upgrade-2"] then data.raw.technology["blueprint-shotgun-upgrade-2"].unit.ingredients = {{"automation-science-pack", 2}, {"py-science-pack-1", 1}} end
    end
    if mods["cybersyn"] then
        if data.raw.technology["cybersyn-train-network"] then
            data.raw.technology["cybersyn-train-network"].unit.ingredients = data.raw.technology["circuit-network"].unit.ingredients
            if data.raw.technology["cybersyn-train-network"].unit.count < 250 then data.raw.technology["cybersyn-train-network"].unit.count = 250 end
        end
    end
    if mods["loaders-modernized"] then
        if data.raw.technology["fast-mdrn-loader"] then data.raw.technology["fast-mdrn-loader"].unit.ingredients = data.raw.technology["logistics-2"].unit.ingredients end
        if data.raw.technology["stack-mdrn-loader"] then data.raw.technology["stack-mdrn-loader"].unit.ingredients = data.raw.technology["fast-mdrn-loader"].unit.ingredients end
    end
    if mods["InserterCranes-for-pymods"] then
        if data.raw.technology["technology-nco-py-crane-mk2-crane"] and data.raw.technology["technology-nco-py-crane-mk2-crane"].unit.count < 1400 then data.raw.technology["technology-nco-py-crane-mk2-crane"].unit.count = 1400 end
        if data.raw.technology["technology-nco-py-crane-mk3-crane"] and data.raw.technology["technology-nco-py-crane-mk3-crane"].unit.count < 2000 then data.raw.technology["technology-nco-py-crane-mk3-crane"].unit.count = 2000 end
        if data.raw.technology["technology-nco-py-crane-mk4-crane"] and data.raw.technology["technology-nco-py-crane-mk4-crane"].unit.count < 3300 then data.raw.technology["technology-nco-py-crane-mk4-crane"].unit.count = 3300 end
    end
    if mods["cranes_pyanodon"] then
        if data.raw.technology["cranes-mk2"] and data.raw.technology["cranes-mk2"].unit.count < 1400 then data.raw.technology["cranes-mk2"].unit.count = 1400 end
        if data.raw.technology["cranes-mk3"] and data.raw.technology["cranes-mk3"].unit.count < 2000 then data.raw.technology["cranes-mk3"].unit.count = 2000 end
        if data.raw.technology["cranes-mk4"] and data.raw.technology["cranes-mk4"].unit.count < 3300 then data.raw.technology["cranes-mk4"].unit.count = 3300 end
    end
end

if settings.startup["pysimple-descriptions"].value ~= "1" or settings.startup["pysimple-storage-tanks"].value then
    local storage_tanks = {
        {id="py-tank-3000", tiles=4, original=30000, adjusted=10000, new=10000},     -- 20 iron,  30 copper,  60 aluminium,  10 lead              ...used in  6 recipes (+1 indirectly)
        {id="py-tank-1000", tiles=9, original=10000, adjusted=10000, new=25000},     -- 10 iron,  10 copper,  20 aluminium,  10 lead              ...used in  0 recipes
        {id="py-tank-1500", tiles=9, original=15000, adjusted=15000, new=25000},     -- 10 iron,  40 copper,  80 aluminium,  10 lead              ...used in  1 recipe  (+5 indirectly)
        {id="storage-tank", tiles=9, original=25000, adjusted=25000, new=25000},     --           40 copper,  80 aluminium,  10 lead,  5 steel    ...used in 14 recipes (+5 indirectly)
        {id="py-tank-4000", tiles=9, original=40000, adjusted=27500, new=25000},     -- 28 iron,                             30 lead              ...used in  3 recipes (+18 indirectly)
        {id="py-tank-7000", tiles=21, original=70000, adjusted=70000, new=70000},    -- 38 iron,  40 copper,  80 aluminium,  40 lead              ...used in  5 recipes
        {id="py-tank-5000", tiles=25, original=50000, adjusted=65000, new=75000},    -- 10 iron,  80 copper, 160 aluminium,  20 lead,  5 steel    ...used in  4 recipes (+1 indirectly)
        {id="py-tank-6500", tiles=25, original=65000, adjusted=75000, new=75000},    -- 51 iron,                             60 lead              ...used in  7 recipes
        {id="py-tank-8000", tiles=36, original=80000, adjusted=125000, new=125000},  -- 60 iron,                             70 lead              ...used in 10 recipes
        {id="py-tank-9000", tiles=49, original=90000, adjusted=180000, new=180000},  -- 45 iron, 110 copper, 220 aluminium,  30 lead, 35 steel    ...used in  1 recipe
        {id="py-tank-10000", tiles=64, original=100000, adjusted=250000, new=250000},-- 56 iron,  40 copper,  80 aluminium, 105 lead              ...used in  1 recipe
        --{id="outpost-fluid", tiles=36, original=40000, adjusted=27500, new=40000} -- caravans themselves seem to use py-tank-4000 internally
    }
    -- renames and/or sorts storage tanks by their dimensions and capacity
    local cap = "original"
    if settings.startup["py-tank-adjust"].value then cap = "adjusted" end
    if settings.startup["pysimple-storage-tanks"].value then
        cap = "new"
        data.raw["storage-tank"]["py-tank-1000"].localised_description = {"description.medium-tank"}
        data.raw["storage-tank"]["py-tank-1500"].localised_description = {"description.medium-tank"}
        data.raw["storage-tank"]["storage-tank"].localised_description = {"description.medium-tank"}
        data.raw["storage-tank"]["py-tank-5000"].localised_description = {"description.good-tank"}
        data.raw["storage-tank"]["outpost-fluid"].fluid_box.volume = 40000
    end
    for i,tank in pairs(storage_tanks) do
        if data.raw["storage-tank"][tank.id] then
            local capacity = data.raw["storage-tank"][tank.id].fluid_box.volume
            if cap == "new" then
                capacity = tonumber(tank[cap]) or 0
                data.raw["storage-tank"][tank.id].fluid_box.volume = capacity
            end
            data.raw["storage-tank"][tank.id].localised_name = {"name.storage", tostring(capacity/1000)}
            data.raw.recipe[tank.id].localised_name = {"name.storage", tostring(capacity/1000)}
            if tank.id ~= "storage-tank" then
                local order = tostring(capacity)
                if capacity < 100000 then order = "0"..order end
                if settings.startup["py-tank-adjust"].value or settings.startup["pysimple-storage-tanks"].value then
                    order = tostring(tank.tiles).."-"..order
                    if tank.tiles < 10 then order = "0"..order end
                end
                order = "a-c[py-storage]-"..order
                data.raw.recipe[tank.id].order = order
                data.raw.item[tank.id].order = order
            end
        end
    end
end

if settings.startup["pysimple-storage-chests"].value and not mods["pyhardmode"] then
    local storage_chests = {
        ["container"] = {
            ["py-shed-basic"] = 100,
            ["py-storehouse-basic"] = 250,
        },
        ["logistic-container"] = {
            ["py-shed-storage"] = 100,
            ["py-shed-passive-provider"] = 100,
            ["py-shed-buffer"] = 100,
            ["py-shed-requester"] = 100,
            ["py-shed-active-provider"] = 100,
            ["py-storehouse-storage"] = 250,
            ["py-storehouse-passive-provider"] = 250,
            ["py-storehouse-buffer"] = 250,
            ["py-storehouse-requester"] = 250,
            ["py-storehouse-active-provider"] = 250,
        },
    }
    for kind,things in pairs(storage_chests) do
        for name,size in pairs(things) do
            if data.raw[kind][name] then
                data.raw[kind][name].inventory_size = size
            end
        end
    end
end

if settings.startup["pysimple-descriptions"].value ~= "1" then
    local locale_entries = {
        ["name"] = {
            ["recipe"] = {
                "battery-mk00", "portable-gasoline-generator", "nexelit-battery-recharge", "nexelit-battery", "quantum-battery-recharge", "quantum-battery", "poorman-wood-fence",
                "py-gas-vent", "py-sinkhole", "py-burner", "tailings-pond", "oil-boiler-mk01", "multiblade-turbine-mk01", "dino-dig-site", "fenxsb-alloy-2",
                "py-science-pack-1", "py-science-pack-2", "py-science-pack-3", "py-science-pack-4", "py-science-pack-1-turd", "py-science-pack-2-turd", "py-science-pack-3-turd", "py-science-pack-4-turd",
                "py-biomass-powerplant-mk01", "py-biomass-powerplant-mk02", "py-biomass-powerplant-mk03", "py-biomass-powerplant-mk04",
            },
            ["technology"] = { "py-science-pack-1", "py-science-pack-2", "py-science-pack-3", "py-science-pack-4", "biomassplant-mk01", "biomassplant-mk02", "biomassplant-mk03", "biomassplant-mk04" },
            ["item"] = { "py-science-pack-1", "py-science-pack-2", "py-science-pack-3", "py-science-pack-4", "battery-mk00", "portable-gasoline-generator", "used-nexelit-battery", "nexelit-battery", "used-quantum-battery", "quantum-battery", "fenxsb-alloy" },
            ["generator-equipment"] = { "portable-gasoline-generator" },
            ["wall"] = { "poorman-wood-fence" },
            ["storage-tank"] = { "tailings-pond" },
            ["furnace"] = { "py-gas-vent", "py-sinkhole", "py-burner" },
            ["boiler"] = { "oil-boiler-mk01" },
            ["solar-panel"] = { "multiblade-turbine-mk01", "multiblade-turbine-mk01-blank" },
            ["assembling-machine"] = { "dino-dig-site", "py-biomass-powerplant-mk01", "py-biomass-powerplant-mk02", "py-biomass-powerplant-mk03", "py-biomass-powerplant-mk04", "oil-boiler-mk01", "py-gas-vent", "py-sinkhole" },
            ["fuel-category"] = { "biomass", "chemical" },
            ["reactor"] = { "py-burner" },
        },
        ["description"] = {
            ["recipe"] = { "nexelit-battery-recharge", "quantum-battery-recharge", "anthracene-gasoline-hydrogenation", "syngas2", "coarse-coal-to-coal" }, -- none of these have descriptions originally (not even "affected by productivity") so nothing will be overwritten
            ["technology"] = {
                "mining-with-fluid", "steel-processing", "ash-separation", "moss-mk01", "seaweed-mk01", "wood-processing", "fluid-handling", "solder-mk01", "alloys-mk01", "py-storage-tanks", "plastics",
                "land-animals-mk01", "water-animals-mk01", "zoology", "boron", "nexelit-mk01", "antimony-mk01", "nickel-mk01", "chromium-mk01",
            },
            ["mining-drill"] = { "burner-mining-drill", "fluid-drill-mk01", "borax-mine" },
            ["storage-tank"] = { "tailings-pond" },
            ["radar"] = { "py-local-radar", "radar" },
            ["assembling-machine"] = { "data-array" },
            ["container"] = { "py-storehouse-basic" },
        }
    }
    local supertypes = {
        ["technology"] = "technology", ["recipe"] = "recipe", ["item"] = "item", ["fluid"] = "item", ["capsule"] = "item", ["tool"] = "item", ["fuel-category"] = "fuel", ["generator-equipment"] = "equipment", ["solar-panel"] = "entity",
        ["wall"] = "entity", ["mining-drill"] = "entity", ["furnace"] = "entity", ["boiler"] = "entity", ["storage-tank"] = "entity", ["electric-energy-interface"] = "entity", ["assembling-machine"] = "entity", ["radar"] = "entity", ["container"] = "entity", ["reactor"] = "entity",
    }
    for desc,desc_groups in pairs(locale_entries) do -- adjusts names and descriptions using the above tables
        for type,items in pairs(desc_groups) do
            for _,item in pairs(items) do
                if data.raw[type] and data.raw[type][item] and supertypes[type] then
                    data.raw[type][item]["localised_"..desc] = {"?", {desc.."."..supertypes[type].."-"..item}, {supertypes[type].."-"..desc.."."..item}, {"entity-"..desc.."."..item}, {"technology-"..desc.."."..item}, {"equipment-"..desc.."."..item}, {"fuel-"..desc.."."..item}, {"item-"..desc.."."..item}}
                elseif debug_errors then
                    error("invalid info: "..type..", "..item)
                end
            end
        end
    end
    if settings.startup["pysimple-descriptions"].value == "3" then -- adjusts multi-product recipe names to include each product so they can be searched the same way as other recipes
        local recipe_blacklist = {["py-sodium-hydroxide"]=true, ["cool-air"]=true} -- these recipe names are just a single product name
        local item_blacklist = {["barrel"]=true, ["cage"]=true, ["cage-antelope"]=true, ["empty-barrel-milk"]=true, ["empty-fuel-canister"]=true, ["empty-gas-canister"]=true, ["empty-proto-tholins-vessel"]=true, ["reinforced-wooden-chest"]=true, ["sack"]=true}
        local recipe_addon = {["fluegas-filtration"]=true, ["coaldust-ash"]=true, ["cobalt-solvent"]=true, ["glycerol-hydrogen"]=true, ["wastewater-recovery"]=true, ["wastewater-filtration"]=true, ["co2-organics"]=true, ["xyhiphoe-hydrocyclone"]=true} -- these single-product recipe names don't include the product name
        for _,recipe in pairs(data.raw.recipe) do
            if recipe.results and #recipe.results > 1 then
                local name_string = {""}
                local count = 0
                local added_results = {}
                if {"recipe-name." .. recipe.name} ~= nil and not recipe_blacklist[recipe.name] then
                    table.insert(name_string, {"?", {"", {"recipe-name." .. recipe.name}, " - "}, ""})
                end
                for _,result in pairs(recipe.results) do -- TODO: order product names ...since the displayed order doesn't seem to always match the internal order, this may require some extra code here
                    if not item_blacklist[result.name] and not added_results[result.name] then
                        local difference = 0
                        for _,ingredient in pairs(recipe.ingredients) do
                            if result.name == ingredient.name and result.type == ingredient.type then
                                local shared_prob = 1
                                if result.shared_probability then shared_prob = result.shared_probability.max - result.shared_probability.min end
                                difference = ingredient.amount / ((result.amount or (result.amount_min + result.amount_max)/2) * (result.independent_probability or 1) * shared_prob)
                            end
                        end
                        if difference < 1 then -- product ignored if the recipe produces less than it consumes
                            if string.sub(tostring(result.name), -7, -1) == "-barrel" then
                                if count > 0 then
                                    table.insert(name_string, {"?", {"", ", ", {"fluid-name." .. string.sub(tostring(result.name), 1, -8)}, {"name.barrel-suffix"}}})
                                else
                                    table.insert(name_string, {"?", {"", {"fluid-name." .. string.sub(tostring(result.name), 1, -8)}, {"name.barrel-suffix"}}})
                                end
                            else
                                if count > 0 then
                                    table.insert(name_string, {"?", {"", ", ", {result.type .. "-name." .. result.name}}, {"", ", ", {"entity-name." .. result.name}}})
                                else
                                    table.insert(name_string, {"?", {result.type .. "-name." .. result.name}, {"entity-name." .. result.name}})
                                end
                            end
                            added_results[result.name] = true
                            count = count + 1
                        end
                    end
                end
                if #name_string > 1 and #name_string <= 20 and count > 1 then
                    recipe["localised_name"] = name_string
                end
            elseif recipe.results and #recipe.results == 1 and {"recipe-name." .. recipe.name} ~= nil and recipe_addon[recipe.name] then -- adds the product name to several single-product recipes which don't include it
                local name_string = {""}
                table.insert(name_string, {"?", {"", {"recipe-name." .. recipe.name}, " - "}, ""})
                table.insert(name_string, {"?", {"entity-name." .. recipe.results[1].name}, {recipe.results[1].type .. "-name." .. recipe.results[1].name}})
                recipe["localised_name"] = name_string
            end
        end
    end
    data.raw.recipe["sea-sponge-sprouts-flagellum"]["localised_name"] = {"", "(2 ×) ", {"item-name.sea-sponge-sprouts"}} -- TODO: Why don't these sea sponge recipes use the correct names by default?
    data.raw.recipe["sea-sponge-sprouts-2-flagellum"]["localised_name"] = {"", "(4 ×) ", {"item-name.sea-sponge-sprouts"}}
    data.raw.recipe["sea-sponge-sprouts-3-flagellum"]["localised_name"] = {"", "(6 ×) ", {"item-name.sea-sponge-sprouts"}}
    data.raw.recipe["sea-sponge-sprouts-4-flagellum"]["localised_name"] = {"", "(8 ×) ", {"item-name.sea-sponge-sprouts"}}
    if settings.startup["pysimple-misc"].value then
        data.raw.recipe["py-science-pack-1-turd"]["localised_name"] = {"name.recipe-py-science-pack-1-turd-rebalanced"}
        data.raw.recipe["py-science-pack-2-turd"]["localised_name"] = {"name.recipe-py-science-pack-2-turd-rebalanced"}
    end

    local turd_item = {
        ["item"] = {"chlorinated-water", "lacquer-resin", "paper-towel", "kicalk-dry", "deadhead", "nutrient", "navens-abomination", "abacus", "cags", "saddle", "worm", "alcl3", "fungicide", "cottongut-food-03", "vonix-den-mk04"},
        ["module"] = {"py-sawblade-module-mk01", "py-sawblade-module-mk02", "py-sawblade-module-mk03", "py-sawblade-module-mk04", "anti-lope", "neutra-lope", "pos-tilope", "dingrits-alpha"},
        ["assembling-machine"] = {"vonix-den-mk04"},
    }
    local turd_replacement = {
        ["burner-generator"] = {"generator-1-turd"},
        ["assembling-machine"] = {
            "advanced-bio-reactor-mk01-turd1", "advanced-bio-reactor-mk02-turd1", "advanced-bio-reactor-mk03-turd1", "advanced-bio-reactor-mk04-turd1",
            "advanced-bio-reactor-mk01-turd2", "advanced-bio-reactor-mk02-turd2", "advanced-bio-reactor-mk03-turd2", "advanced-bio-reactor-mk04-turd2",
            "advanced-bio-reactor-mk01-turd3", "advanced-bio-reactor-mk02-turd3", "advanced-bio-reactor-mk03-turd3", "advanced-bio-reactor-mk04-turd3",
            "fish-farm-mk01-turd", "fish-farm-mk02-turd", "fish-farm-mk03-turd", "fish-farm-mk04-turd",
            "wpu-mk01-turd", "wpu-mk02-turd", "wpu-mk03-turd", "wpu-mk04-turd",
        },
        ["furnace"] = {"compost-plant-mk01-turd", "compost-plant-mk02-turd", "compost-plant-mk03-turd", "compost-plant-mk04-turd"},
        ["module"] = {"digosaurus-turd", "thikat-turd", "work-o-dile-turd"},
        ["item-with-tags"] = {"caravan-turd", "fluidavan-turd", "flyavan-turd", "nukavan-turd"},
        ["unit"] = {"digosaurus-turd", "thikat-turd", "work-o-dile-turd"},
    }
    -- adds "T.U.R.D." text to TURD-related items/entities
    for kind,names in pairs(turd_item) do
        for _,name in pairs(names) do
            if data.raw[kind][name] then
                py.add_to_description(data.raw[kind][name], nil, {"turd.font", {"description.pysimple-turd-item"}})
            end
        end
    end
    for kind,names in pairs(turd_replacement) do
        for _,name in pairs(names) do
            if data.raw[kind][name] then
                py.add_to_description(data.raw[kind][name], nil, {"turd.font", {"description.pysimple-turd"}})
            end
        end
    end
    if data.raw.recipe["zipir1-pyvoid-hatchery"] then py.add_to_description(data.raw.recipe["zipir1-pyvoid-hatchery"], nil, {"turd.font", {"turd.recipe-replacement"}}) end

    -- sets "rocket capacity" to be the same as the stack size (removes "too heavy for a rocket!" text)
    if feature_flags["space_travel"] and not (mods["space-age"] or mods["pystellarexpedition"]) then
        local kinds = {"item", "module", "item-with-tags", "item-with-entity-data", "gun", "ammo", "capsule", "tool", "repair-tool", "rail-planner", "armor"}
        for _,kind in pairs(kinds) do
            if data.raw[kind] then
                for _,thing in pairs(data.raw[kind]) do
                    if thing and thing.stack_size and (thing.send_to_orbit_mode == nil or thing.send_to_orbit_mode.includes == "not-sendable") and not thing.rocket_launch_products then
                        thing.weight = 1000000 / thing.stack_size
                    end
                end
            end
        end
    end
end

if settings.startup["pysimple-graphics"].value or technology_adjustments ~= "1" then
    local tech_icons = {
        ["py-storage-tanks"] = {icon="__base__/graphics/technology/fluid-handling.png", size=256},
        ["fluid-handling"] = {icon="__base__/graphics/icons/fluid/barreling/barrel-fill.png", size=64},
    }
    for tech,info in pairs(tech_icons) do
        if data.raw.technology[tech] then
            data.raw.technology[tech].icon = info.icon
            data.raw.technology[tech].icon_size = info.size
        end
    end
end

if settings.startup["pysimple-graphics"].value then
    if not mods["quality"] and data.raw.sprite["quality_info"] then -- hides irrelevant quality diamonds (they are shown if any feature flag is enabled, not just if the quality mod is enabled)
        data.raw.sprite["quality_info"].filename = "__core__/graphics/empty.png"
    end
    if data.raw.recipe["molybdenum-concentrate"] then
        data.raw.recipe["molybdenum-concentrate"].icon = data.raw.item["molybdenum-concentrate"].icon
    end
    if data.raw.recipe["pregnant-solution"] then
        data.raw.recipe["pregnant-solution"].icon = data.raw.fluid["pregnant-solution"].icon
    end
    if data.raw.recipe["raw-ralesia-extract"] then
        data.raw.recipe["raw-ralesia-extract"].icon = data.raw.fluid["raw-ralesia-extract"].icon
    end
    if data.raw.recipe["myoglobin"] then
        data.raw.recipe["myoglobin"].icon = data.raw.item["myoglobin"].icon
    end
    if data.raw.recipe["molybdenum-concentrate"] then
        data.raw.recipe["molybdenum-concentrate"].icon = data.raw.item["molybdenum-concentrate"].icon
    end
    if data.raw.recipe["arqad-maggots-1"] then
        data.raw.recipe["arqad-maggots-1"].icons = nil
    end
    local layers = {
        ["py-steel"] = 7,
        ["py-asphalt"] = 8,
        ["py-coal-tile"] = 9,
        ["lab-white"] = 10,
        ["py-iron-oxide"] = 23,
        ["py-nexelit"] = 24,
        ["py-iron"] = 25,
        ["py-aluminium"] = 26,
        ["py-limestone"] = 27,
        ["red-refined-concrete"] = 28,
        ["orange-refined-concrete"] = 29,
        ["yellow-refined-concrete"] = 30,
        ["acid-refined-concrete"] = 31,
        ["green-refined-concrete"] = 32,
        ["cyan-refined-concrete"] = 33,
        ["blue-refined-concrete"] = 34,
        ["purple-refined-concrete"] = 35,
        ["pink-refined-concrete"] = 36,
        ["brown-refined-concrete"] = 37,
        ["black-refined-concrete"] = 38,
    }
    for name,layer in pairs(layers) do
        if data.raw.tile[name] then
            data.raw.tile[name].layer = layer
            data.raw.tile[name].transition_overlay_layer_offset = 0
        end
    end
    local colors = {
        ["tile"] = {
            ["py-coal-tile"] = {0, 0, 0, 255},
            ["py-asphalt"] = {25, 25, 25, 255},
            ["py-steel"] = {50, 50, 50, 1},
            ["py-limestone"] = {158, 139, 121, 1},
            ["py-iron-oxide"] = {101, 39, 0, 1},
            ["py-iron"] = {90, 85, 75, 1},
            ["py-aluminium"] = {140, 133, 130, 1},
            ["py-nexelit"] = {17, 83, 127, 1},
            ["black-refined-concrete"] = {40, 40, 40, 127},
            ["brown-refined-concrete"] = {73, 50, 35, 127},
            ["red-refined-concrete"] = {153, 41, 33, 127},
            ["orange-refined-concrete"] = {153, 95, 37, 127},
            ["yellow-refined-concrete"] = {153, 123, 32, 127},
            ["acid-refined-concrete"] = {112, 153, 19, 127},
            ["green-refined-concrete"] = {30, 153, 45, 127},
            ["cyan-refined-concrete"] = {54, 153, 137, 127},
            ["blue-refined-concrete"] = {58, 110, 153, 127},
            ["purple-refined-concrete"] = {121, 63, 140, 127},
            ["pink-refined-concrete"] = {153, 107, 120, 127},
            ["sut-panel"] = {0, 127, 160, 255},
        },
        ["resource"] = {
            ["ore-quartz"] = {255, 203, 251, 255},
            ["quartz-rock"] = {255, 203, 251, 255},
            ["ore-zinc"] = {38, 229, 135, 255},
            ["zinc-rock"] = {38, 229, 135, 255},
            ["ore-lead"] = {80, 80, 80, 255},
            ["lead-rock"] = {80, 80, 80, 255},
            ["ore-titanium"] = {135, 94, 166, 255},
            ["titanium-rock"] = {135, 94, 166, 255},
            ["ore-nickel"] = {3, 106, 0, 255},
            ["nickel-rock"] = {3, 106, 0, 255},
            ["ore-nexelit"] = {75, 178, 222, 255},
            ["antimonium"] = {154, 20, 48, 255},
            ["molybdenum-ore"] = {4, 66, 76, 255},
            ["niobium"] = {35, 96, 148, 255},
            ["ree"] = {101, 82, 0, 255},
            ["rare-earth-bolide"] = {101, 82, 0, 255},
            ["oil-sand"] = {113, 51, 0, 255},
            ["uranium-rock"] = {0, 178, 0, 255},
            ["copper-rock"] = {204, 98, 54, 255},
            ["iron-rock"] = {105, 133, 147, 255},
            ["salt-rock"] = {254, 254, 254, 255},
            ["phosphate-rock"] = {195, 111, 176, 255},
            ["phosphate-rock-02"] = {195, 111, 176, 255},
            ["bitumen-seep"] = {116, 0, 101, 255},
            ["tar-patch"] = {28, 73, 60, 255},
            ["natural-gas-mk01"] = {203, 142, 11, 255},
            ["natural-gas-mk02"] = {203, 142, 11, 255},
            ["natural-gas-mk03"] = {203, 142, 11, 255},
            ["natural-gas-mk04"] = {203, 142, 11, 255},
        },
        ["unit"] = {
            ["aerial-blimp-mk01"] = {0, 127, 160, 255},
            ["aerial-blimp-mk02"] = {0, 127, 160, 255},
            ["aerial-blimp-mk03"] = {0, 127, 160, 255},
            ["aerial-blimp-mk04"] = {0, 127, 160, 255},
        },
        ["electric-energy-interface"] = {
            ["microwave-receiver"] = {0, 127, 160, 255},
            ["sut"] = {0, 127, 160, 255},
        },
        ["solar-panel"] = {
            ["solar-panel-mk01"] = {0, 127, 160, 255},
            ["solar-panel-mk02"] = {0, 127, 160, 255},
            ["solar-panel-mk03"] = {0, 127, 160, 255},
            ["solar-panel-mk04"] = {0, 127, 160, 255},
            ["tidal-mk01-solar"] = {0, 127, 160, 255},
            ["tidal-mk02-solar"] = {0, 127, 160, 255},
            ["tidal-mk03-solar"] = {0, 127, 160, 255},
            ["tidal-mk04-solar"] = {0, 127, 160, 255},
            ["anti-solar"] = {0, 127, 160, 255},
            ["multiblade-turbine-mk01"] = {0, 127, 160, 255},
            ["multiblade-turbine-mk03"] = {0, 127, 160, 255},
            ["multiblade-turbine-mk01-blank"] = {0, 127, 160, 255},
            ["multiblade-turbine-mk03-blank"] = {0, 127, 160, 255},
            ["vawt-turbine-mk01"] = {0, 127, 160, 255},
            ["vawt-turbine-mk02"] = {0, 127, 160, 255},
            ["vawt-turbine-mk03"] = {0, 127, 160, 255},
            ["vawt-turbine-mk04"] = {0, 127, 160, 255},
            ["hawt-turbine-mk01"] = {0, 127, 160, 255},
            ["hawt-turbine-mk02"] = {0, 127, 160, 255},
            ["hawt-turbine-mk03"] = {0, 127, 160, 255},
            ["hawt-turbine-mk04"] = {0, 127, 160, 255},
            ["hawt-turbine-mk01-blank"] = {0, 127, 160, 255},
            ["hawt-turbine-mk02-blank"] = {0, 127, 160, 255},
            ["hawt-turbine-mk03-blank"] = {0, 127, 160, 255},
            ["hawt-turbine-mk04-blank"] = {0, 127, 160, 255},
        },
        ["simple-entity-with-owner"] = {
            ["tidal-mk01"] = {0, 127, 160, 255},
            ["tidal-mk02"] = {0, 127, 160, 255},
            ["tidal-mk03"] = {0, 127, 160, 255},
            ["tidal-mk04"] = {0, 127, 160, 255},
        },
        ["burner-generator"] = {
            ["generator-1"] = {0, 127, 160, 255},
            ["generator-1-turd"] = {0, 127, 160, 255},
            ["generator-2"] = {0, 127, 160, 255},
            ["py-rtg"] = {0, 127, 160, 255},
        },
    }
    for kind,things in pairs(colors) do
        for name,color in pairs(things) do
            if data.raw[kind][name] then
                data.raw[kind][name].map_color = color
            end
        end
    end
    local sounds = {
        ["assembling-machine"] = {
            ["rhe"] = {working=0.6, idle=0.2},
            ["sap-extractor-mk01"] = {working=0.4, idle=0.1},
            ["sap-extractor-mk02"] = {working=0.4, idle=0.1},
            ["sap-extractor-mk03"] = {working=0.4, idle=0.1},
            ["sap-extractor-mk04"] = {working=0.4, idle=0.1},
            ["eaf-mk01"] = {working=0.8, idle=0.2},
            ["eaf-mk02"] = {working=0.8, idle=0.2},
            ["eaf-mk03"] = {working=0.8, idle=0.2},
            ["eaf-mk04"] = {working=0.8, idle=0.2},
        }
    }
    for kind,things in pairs(sounds) do
        for name,details in pairs(things) do
            if data.raw[kind][name] and data.raw[kind][name].working_sound then
                if data.raw[kind][name].working_sound.sound and data.raw[kind][name].working_sound.sound.volume then
                    data.raw[kind][name].working_sound.sound.volume = details.working
                end
                if data.raw[kind][name].working_sound.idle_sound and data.raw[kind][name].working_sound.idle_sound.volume then
                    data.raw[kind][name].working_sound.idle_sound.volume = details.idle
                end
            end
        end
    end

    local tall_entities = {
        ["assembling-machine"] = {
            "nuclear-reactor-mox-mk01", "nuclear-reactor-mox-mk02", "cooling-tower-mk02", "rhe", "drp",
            "neutron-absorber-mk01", "neutron-absorber-mk02", "neutron-absorber-mk03", "neutron-absorber-mk04",
            "neutron-moderator-mk01", "neutron-moderator-mk02", "neutron-moderator-mk03", "neutron-moderator-mk04",
            "tholin-atm-mk01", "tholin-atm-mk02", "tholin-atm-mk03", "tholin-atm-mk04",
            "advanced-foundry-mk01", "advanced-foundry-mk02", "advanced-foundry-mk03", "advanced-foundry-mk04",
            "solid-separator", "solid-separator-mk02", "solid-separator-mk03", "solid-separator-mk04", "solid-separator-mk00",
            "centrifuge-mk01", "centrifuge-mk02", "centrifuge-mk03", "centrifuge-mk04",
            "trits-reef-mk01", "trits-reef-mk02", "trits-reef-mk03", "trits-reef-mk04",
        },
        ["generator"] = {"steam-turbine-mk02", "steam-turbine-mk04"},
        ["electric-energy-interface"] = {"sut"},
        ["boiler"] = {"solar-tower-building"},
        ["roboport"] = {"py-ze-mk02", "py-ze-mk03"},
        ["mining-drill"] = {"aluminium-mine", "geothermal-plant-mk01", "natural-gas-derrick-mk01", "natural-gas-derrick-mk02", "natural-gas-derrick-mk03", "natural-gas-derrick-mk04"},
        ["furnace"] = {"compost-plant-mk00"},
        ["tree"] = {
            "tree-01", "tree-02", "tree-02-red", "tree-03", "tree-04", "tree-05", "tree-06", "tree-06-brown", "tree-07", "tree-08", "tree-08-brown", "tree-08-red", "tree-09", "tree-09-brown", "tree-09-red", -- vanilla
            "tree-plant", "yumako-tree", "jellystem", "slipstack", "funneltrunk", "hairyclubnub", "teflilly", "lickmaw", "stingfrond", "boompuff", "sunnycomb", -- space age
            "tree-desert-a", "tree-desert-b", "tree-desert-c", "tree-desert-d", "tree-desert-e", "tree-desert-f", "tree-desert-g", "tree-desert-h", "tree-desert-i", "tree-desert-j", "tree-desert-k", "tree-desert-l", "tree-desert-m", "tree-desert-n", -- alien biomes (4 lines)
            "tree-dryland-a", "tree-dryland-b", "tree-dryland-c", "tree-dryland-d", "tree-dryland-e", "tree-dryland-f", "tree-dryland-g", "tree-dryland-h", "tree-dryland-i", "tree-dryland-j", "tree-dryland-k", "tree-dryland-l", "tree-dryland-m", "tree-dryland-n", "tree-dryland-o",
            "tree-grassland-a", "tree-grassland-b", "tree-grassland-c", "tree-grassland-d", "tree-grassland-e", "tree-grassland-f", "tree-grassland-g", "tree-grassland-h", "tree-grassland-h2", "tree-grassland-h3", "tree-grassland-i", "tree-grassland-j", "tree-grassland-k", "tree-grassland-l", "tree-grassland-m", "tree-grassland-n", "tree-grassland-o", "tree-grassland-p", "tree-grassland-q",
            "tree-palm-a", "tree-palm-b", "tree-snow-a", "tree-volcanic-a", "tree-wetland-a", "tree-wetland-b", "tree-wetland-c", "tree-wetland-d", "tree-wetland-e", "tree-wetland-f", "tree-wetland-g", "tree-wetland-h", "tree-wetland-i", "tree-wetland-j", "tree-wetland-k", "tree-wetland-l", "tree-wetland-m", "tree-wetland-n", "tree-wetland-o",
        },
        ["construction-robot"] = {"py-construction-robot-mk01", "py-construction-robot-mk02", "py-construction-robot-mk03", "py-construction-robot-mk04"},
        ["logistic-robot"] = {"py-logistic-robot-mk01", "py-logistic-robot-mk02", "py-logistic-robot-mk03", "py-logistic-robot-mk04"},
    }
    for kind,entities in pairs(tall_entities) do
        for _,name in pairs(entities) do
            if data.raw[kind][name] then
                data.raw[kind][name].tall = true
            end
        end
    end
    if mods["PyBlock"] and data.raw["assembling-machine"]["ddc-mk00"] and data.raw["assembling-machine"]["ddc-mk00"].graphics_set.working_visualisations[1].animation.width == 20 then
        data.raw["assembling-machine"]["ddc-mk00"].graphics_set.working_visualisations[1].animation = {
            filename = "__base__/graphics/entity/stone-furnace/stone-furnace-fire.png",
            priority = "extra-high",
            line_length = 8,
            width = 41,
            height = 100,
            frame_count = 48,
            axially_symmetrical = false,
            direction_count = 1,
            shift = util.by_pixel(-0.75, 21.5),
            scale = 0.5
          }
    end

    -- updates production/consumption graphs to be more accurate for recipes which have matching ingredients and products
    local function adjust_recipe_stats(stat_changes)
        for name,infos in pairs(stat_changes) do
            local recipe = data.raw.recipe[name]
            if recipe then
                for _,info in pairs(infos) do
                    if info.ing then
                        for i,ingredient in pairs(recipe.ingredients) do
                            if ingredient.name == info.ing then
                                ingredient.ignored_by_stats = info.amount
                            end
                        end
                    elseif info.res then
                        for i,result in pairs(recipe.results) do
                            if result.name == info.res then
                                result.ignored_by_stats = info.amount
                            end
                        end
                    end
                end
            end
        end
    end
    local stat_changes = { -- TODO: Should these changes be handled programmatically instead?
        ["limestone-void"] = {{ing="soil", amount=2}, {ing="limestone", amount=2}},
        ["cool-steam-250-to-150"] = {{ing="steam", amount=200}, {res="steam", amount=200}},
        ["cool-steam-500-to-250"] = {{ing="steam", amount=200}, {res="steam", amount=200}},
        ["cool-steam-1000-to-500"] = {{ing="steam", amount=200}, {res="steam", amount=200}},
        ["cool-steam-2000-to-1000"] = {{ing="steam", amount=200}, {res="steam", amount=200}},
        ["cool-pressured-steam-2000-to-1000"] = {{ing="pressured-steam", amount=200}, {res="pressured-steam", amount=200}},
        ["cool-pressured-steam-3000-to-2000"] = {{ing="pressured-steam", amount=200}, {res="pressured-steam", amount=200}},
        ["cool-pressured-steam-4000-to-3000"] = {{ing="pressured-steam", amount=200}, {res="pressured-steam", amount=200}},
        ["cool-pressured-steam-5000-to-4000"] = {{ing="pressured-steam", amount=200}, {res="pressured-steam", amount=200}},
        ["purex-antimony-void"] = {{ing="plastic-bar", amount=2}},
        ["sulfur-void-water"] = {{ing="water", amount=10}},
        ["sodium-carbonate-from-solution"] = {{ing="ammonia", amount=95}, {res="ammonia", amount=95}},
        ["fine-powdered-biomass"] = {{ing="powdered-biomass", amount=1}, {res="powdered-biomass", amount=1}},
        ["fine-powdered-biomass-irragration"] = {{ing="powdered-biomass", amount=1}, {res="powdered-biomass", amount=1}},
        ["nisi"] = {{ing="cobalt-extract", amount=1}, {res="cobalt-extract", amount=1}},
        ["cheap-retrovirus"] = {{ing="retrovirus", amount=1}},
        ["formamide"] = {{ing="methanol", amount=100}},
        ["petroleum-gas2"] = {{ing="bacteria-2", amount=50}},
        ["guano-manure"] = {{ing="manure", amount=8}},
        ["naphtha-arqad"] = {{ing="arqad-maggot", amount=10}},
        ["moondrop-seeds"] = {{ing="moondrop", amount=2}},
        ["moss-mk02r"] = {{ing="moss-mk02", amount=2}},
        ["moss-mk03r"] = {{ing="moss-mk03", amount=2}},
        ["moss-mk04r"] = {{ing="moss-mk04", amount=2}},
        ["Moss-3-without-sludge"] = {{ing="coarse", amount=5}, {res="coarse", amount=5}},
        ["Moss-4-without-sludge"] = {{ing="coarse", amount=15}, {res="coarse", amount=15}},
        ["Moss-5-without-sludge"] = {{ing="coarse", amount=15}, {res="coarse", amount=15}},
        ["ralesia-mk02-breeder"] = {{ing="ralesia-seeds-mk02", amount=1}, {res="ralesia-seeds-mk02", amount=1}},
        ["ralesia-mk03-breeder"] = {{ing="ralesia-seeds-mk03", amount=1}, {res="ralesia-seeds-mk03", amount=1}},
        ["ralesia-mk04-breeder"] = {{ing="ralesia-seeds-mk04", amount=1}, {res="ralesia-seeds-mk04", amount=1}},
        ["kicalk-1-saline"] = {{ing="kicalk-seeds", amount=4}, {res="kicalk-seeds", amount=4}},
        ["kicalk-2-saline"] = {{ing="kicalk-seeds", amount=8}, {res="kicalk-seeds", amount=8}},
        ["kicalk-3-saline"] = {{ing="kicalk-seeds", amount=12}, {res="kicalk-seeds", amount=12}},
        ["kicalk-4-saline"] = {{ing="kicalk-seeds", amount=15}, {res="kicalk-seeds", amount=15}},
        ["kicalk-5-saline"] = {{ing="kicalk-seeds", amount=15}, {res="kicalk-seeds", amount=15}},
        ["bioreserve-super-5"] = {{ing="native-flora", amount=400}, {res="native-flora", amount=400}},
        ["bioreserve-super-6"] = {{ing="native-flora", amount=400}, {res="native-flora", amount=400}},
        ["fish-mk02"] = {{ing="fish", amount=5}, {res="fish", amount=5}},
        ["breed-fish-2-agressive-selection"] = {{ing="fish-food-01", amount=1}, {res="fish-food-01", amount=1}},
        ["breed-fish-3-agressive-selection"] = {{ing="fish-food-01", amount=1}, {res="fish-food-01", amount=1}},
        ["breed-fish-4-agressive-selection"] = {{ing="fish-food-01", amount=1}, {res="fish-food-01", amount=1}},
        ["mukmoux-manure-1-mukmoux-turd"] = {{ing="mukmoux-food-01", amount=1}, {res="mukmoux-food-01", amount=1}, {ing="bedding", amount=1}, {res="bedding", amount=1}},
        ["mukmoux-manure-2-mukmoux-turd"] = {{ing="mukmoux-food-01", amount=1}, {res="mukmoux-food-01", amount=1}, {ing="bedding", amount=1}, {res="bedding", amount=1}},
        ["mukmoux-manure-3-mukmoux-turd"] = {{ing="mukmoux-food-02", amount=1}, {res="mukmoux-food-02", amount=1}, {ing="bedding", amount=1}, {res="bedding", amount=1}},
        ["mukmoux-manure-4-mukmoux-turd"] = {{ing="mukmoux-food-02", amount=1}, {res="mukmoux-food-02", amount=1}, {ing="bedding", amount=1}, {res="bedding", amount=1}},
        ["phagnot-mk02-breeder"] = {{ing="phagnot-mk02", amount=1}, {res="phagnot-mk02", amount=1}},
        ["phagnot-mk03-breeder"] = {{ing="phagnot-mk03", amount=1}, {res="phagnot-mk03", amount=1}},
        ["phagnot-mk04-breeder"] = {{ing="phagnot-mk04", amount=1}, {res="phagnot-mk04", amount=1}},
        ["zipir-a-1-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["zipir-a-2-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["zipir-a-3-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["zipir-a-4-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["zipir-a-5-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["zipir-a-6-suicide"] = {{ing="zipir-eggs", amount=2}, {res="zipir-eggs", amount=2}},
        ["numal-raising-6"] = {{ing="numal-egg", amount=20}, {res="numal-egg", amount=20}},
        ["numal-raising-6-deuterium"] = {{ing="numal-egg", amount=20}, {res="numal-egg", amount=20}},
        ["earth-generic-sample-duplication"] = {{ing="earth-generic-sample", amount=1}},
        ["vrauks-earth-sample-turd"] = {{ing="earth-generic-sample", amount=1}, {res="earth-generic-sample", amount=1}},
        ["auog-earth-sample-turd"] = {{ing="earth-generic-sample", amount=1}, {res="earth-generic-sample", amount=1}},
        ["numal-earth-sample-turd"] = {{ing="earth-generic-sample", amount=1}, {res="earth-generic-sample", amount=1}},
        ["korlex-earth-sample-turd"] = {{ing="earth-cow-sample", amount=2}, {res="earth-cow-sample", amount=2}},
        ["zungror-earth-sample-turd"] = {{ing="earth-spider-sample", amount=1}, {res="earth-spider-sample", amount=1}, {ing="strorix-unknown-sample", amount=1}, {res="strorix-unknown-sample", amount=1}},
        ["xeno-earth-sample-turd"] = {{ing="strorix-unknown-sample", amount=1}, {res="strorix-unknown-sample", amount=1}},
        ["gobachov-earth-sample-turd"] = {{ing="earth-generic-sample", amount=1}, {res="earth-generic-sample", amount=1}},
        ["huzu-earth-sample-turd"] = {{ing="earth-generic-sample", amount=1}, {res="earth-generic-sample", amount=1}},
        ["thikat-earth-sample-turd"] = {{ing="earth-bear-sample", amount=1}, {res="earth-bear-sample", amount=1}},
        ["phadaisus-earth-sample-turd"] = {{ing="earth-tiger-sample", amount=3}, {res="earth-tiger-sample", amount=3}},
        ["auog-paddock-mk01-with-dirt"] = {{ing="soil", amount=13}, {res="soil", amount=13}, {ing="stone", amount=5}, {res="stone", amount=5}},
    }
    adjust_recipe_stats(stat_changes)
end

if feature_flags["spoiling"] and settings.startup["py-enable-decay"].value and settings.startup["pysimple-decay"].value then -- "rebalance decay times"
    data.raw.item["petri-dish-bacteria"].spoil_ticks = 900
    data.raw.item["agar"].spoil_ticks = 3600
    data.raw.item["cellulose"].spoil_ticks = 7200
end

if settings.startup["pysimple-brains"].value then -- "rebalance brains"
    local recipe_changes = {
        ["brain-cartridge-01"] = {{ing="brain", mult=1/3}, {ing="scrude", mult=5}, {ing="nbalti", mult=5}},
        ["brain-cartridge-02"] = {{ing="brain", mult=2/3}, {ing="navens", mult=5}, {ing="glass", mult=5}},
        ["brain-cartridge-03"] = {{ing="eva", mult=2}, {ing="molybdenum-plate", mult=2}},
        ["brain-cartridge-04"] = {{ing="brain", mult=4/3}},
        ["bio-scafold"] = {{ing="chitin", mult=3/20}, {ing="bonemeal", mult=12/5}},
        ["bio-scafold-with-lamp"] = {{ing="chitin", mult=3/20}, {ing="bonemeal", mult=12/5}},
    }
    for name,infos in pairs(recipe_changes) do
        local recipe = data.raw.recipe[name]
        if recipe then
            for _,info in pairs(infos) do
                for i,ingredient in pairs(recipe.ingredients) do
                    if ingredient.name == info.ing then
                        recipe.ingredients[i].amount = math.floor(recipe.ingredients[i].amount * info.mult)
                    end
                end
            end
        end
    end
end

-- the "rebalance power generation", "rebalance biomass", "rebalance TURDs", and "other balance changes" settings have adjustments in data-updates.lua

if data.raw["map-gen-presets"]["default"]["py-recommended"] then -- adds new map generation presets
    data.raw["map-gen-presets"]["default"]["py-streamlined"] = table.deepcopy(data.raw["map-gen-presets"]["default"]["py-recommended"])
    data.raw["map-gen-presets"]["default"]["py-streamlined"].order = "hb"
    data.raw["map-gen-presets"]["default"]["py-streamlined"].basic_settings.autoplace_controls["iron-ore"] = { frequency = 0.33, size = 0.75, richness = 6 }
    data.raw["map-gen-presets"]["default"]["py-streamlined"].basic_settings.autoplace_controls["copper-ore"] = { frequency = 0.33, size = 0.75, richness = 6 }
    data.raw["map-gen-presets"]["default"]["py-streamlined"].basic_settings.autoplace_controls["stone"] = { frequency = 0.75, size = 0.75, richness = 6 }
    data.raw["map-gen-presets"]["default"]["py-streamlined"].basic_settings.autoplace_controls["salt-rock"] = { frequency = 0.5, richness = 5 }
    data.raw["map-gen-presets"]["default"]["py-lean"] = table.deepcopy(data.raw["map-gen-presets"]["default"]["py-recommended"])
    data.raw["map-gen-presets"]["default"]["py-lean"].order = "hc"
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["stone"] = { frequency = 0.33, size = 0.75, richness = 6 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["uranium-ore"] = { frequency = 0.33, size = 0.75, richness = 1.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["antimonium"] = { frequency = 0.33, size = 0.75, richness = 1.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ree"] = { frequency = 0.33, size = 0.75, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-aluminium"] = { frequency = 0.33, size = 0.75, richness = 0.33 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-bioreserve"] = { frequency = 0.33, size = 0.75, richness = 2 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-nexelit"] = { frequency = 0.33, size = 0.75, richness = 0.33 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["borax"] = { frequency = 0.33, size = 0.75, richness = 2 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-chromium"] = { frequency = 0.33, size = 0.75, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-lead"] = { frequency = 0.33, size = 0.75, richness = 0.75 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["molybdenum-ore"] = { frequency = 0.33, size = 0.75, richness = 0.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-nickel"] = { frequency = 0.33, size = 0.75, richness = 0.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["niobium"] = { frequency = 0.33, size = 0.75, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["oil-sand"] = { frequency = 0.33, size = 0.75, richness = 0.75 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-quartz"] = { frequency = 0.33, size = 0.75, richness = 1.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["raw-coal"] = { frequency = 0.33, size = 0.75, richness = 1.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-tin"] = { frequency = 0.33, size = 0.75, richness = 0.75 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-titanium"] = { frequency = 0.33, size = 0.75, richness = 0.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["ore-zinc"] = { frequency = 0.33, size = 0.75, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["aluminium-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["chromium-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["coal-rock"] = { frequency = 0.33, size = 1, richness = 0.75 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["geothermal-crack"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["copper-rock"] = { frequency = 0.33, size = 1, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["iron-rock"] = { frequency = 0.33, size = 1, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["lead-rock"] = { frequency = 0.33, size = 1, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["nickel-rock"] = { frequency = 0.33, size = 1, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["phosphate-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["phosphate-rock-02"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["quartz-rock"] = { frequency = 0.33, size = 1, richness = 0.75 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["rare-earth-bolide"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["regolites"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["salt-rock"] = { frequency = 0.33, size = 1, richness = 0.5 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["sulfur-patch"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["tin-rock"] = { frequency = 0.33, size = 1, richness = 0.25 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["titanium-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["uranium-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["volcanic-pipe"] = { frequency = 0.33, size = 1, richness = 0.17 }
    data.raw["map-gen-presets"]["default"]["py-lean"].basic_settings.autoplace_controls["zinc-rock"] = { frequency = 0.33, size = 1, richness = 0.17 }
end

-- Temporary initialization of circuit connection data for entities which should eventually be handled by core py mods (the connector positions are also adjusted in circuit-connections.lua)
if data.raw["pipe-to-ground"]["niobium-pipe-to-ground"] and not data.raw["pipe-to-ground"]["niobium-pipe-to-ground"].circuit_connector then
    data.raw["pipe-to-ground"]["niobium-pipe-to-ground"].circuit_connector = data.raw["pipe-to-ground"]["pipe-to-ground"].circuit_connector
    data.raw["pipe-to-ground"]["niobium-pipe-to-ground"].draw_circuit_wires = data.raw["pipe-to-ground"]["pipe-to-ground"].draw_circuit_wires
    data.raw["pipe-to-ground"]["niobium-pipe-to-ground"].circuit_wire_max_distance = data.raw["pipe-to-ground"]["pipe-to-ground"].circuit_wire_max_distance
    data.raw["pipe-to-ground"]["niobium-pipe-to-ground"].default_fluid_temperature_signal = data.raw["pipe-to-ground"]["pipe-to-ground"].default_fluid_temperature_signal
end
if data.raw["pipe-to-ground"]["ht-pipes-to-ground"] and not data.raw["pipe-to-ground"]["ht-pipes-to-ground"].circuit_connector then
    data.raw["pipe-to-ground"]["ht-pipes-to-ground"].circuit_connector = data.raw["pipe-to-ground"]["pipe-to-ground"].circuit_connector
    data.raw["pipe-to-ground"]["ht-pipes-to-ground"].draw_circuit_wires = data.raw["pipe-to-ground"]["pipe-to-ground"].draw_circuit_wires
    data.raw["pipe-to-ground"]["ht-pipes-to-ground"].circuit_wire_max_distance = data.raw["pipe-to-ground"]["pipe-to-ground"].circuit_wire_max_distance
    data.raw["pipe-to-ground"]["ht-pipes-to-ground"].default_fluid_temperature_signal = data.raw["pipe-to-ground"]["pipe-to-ground"].default_fluid_temperature_signal
end
if data.raw["boiler"]["lrf-panel-mk01"] and not data.raw["boiler"]["lrf-panel-mk01"].circuit_connector then
    data.raw["boiler"]["lrf-panel-mk01"].circuit_connector = {{},{},{},{}}
    data.raw["boiler"]["lrf-panel-mk01"].draw_circuit_wires = true
    data.raw["boiler"]["lrf-panel-mk01"].circuit_wire_max_distance = 14
end
if data.raw["boiler"]["stirling-concentrator"] and not data.raw["boiler"]["stirling-concentrator"].circuit_connector then
    data.raw["boiler"]["stirling-concentrator"].circuit_connector = {{},{},{},{}}
    data.raw["boiler"]["stirling-concentrator"].draw_circuit_wires = true
    data.raw["boiler"]["stirling-concentrator"].circuit_wire_max_distance = 14
end
if data.raw["boiler"]["solar-tower-building"] and not data.raw["boiler"]["solar-tower-building"].circuit_connector then
    data.raw["boiler"]["solar-tower-building"].circuit_connector = {{},{},{},{}}
    data.raw["boiler"]["solar-tower-building"].draw_circuit_wires = true
    data.raw["boiler"]["solar-tower-building"].circuit_wire_max_distance = 14
end
if data.raw["boiler"]["oil-boiler-mk01"] and not data.raw["boiler"]["oil-boiler-mk01"].circuit_connector then
    data.raw["boiler"]["oil-boiler-mk01"].circuit_connector = {{},{},{},{}}
    data.raw["boiler"]["oil-boiler-mk01"].draw_circuit_wires = true
    data.raw["boiler"]["oil-boiler-mk01"].circuit_wire_max_distance = 14
end
if data.raw["assembling-machine"]["oil-boiler-mk01"] and not data.raw["assembling-machine"]["oil-boiler-mk01"].circuit_connector then
    data.raw["assembling-machine"]["oil-boiler-mk01"].circuit_connector = {{},{},{},{}}
    data.raw["assembling-machine"]["oil-boiler-mk01"].draw_circuit_wires = true
    data.raw["assembling-machine"]["oil-boiler-mk01"].circuit_wire_max_distance = 14
end
if data.raw["boiler"]["oil-boiler-mk01-legacy"] and not data.raw["boiler"]["oil-boiler-mk01-legacy"].circuit_connector then
    data.raw["boiler"]["oil-boiler-mk01-legacy"].circuit_connector = {{},{},{},{}}
    data.raw["boiler"]["oil-boiler-mk01-legacy"].draw_circuit_wires = true
    data.raw["boiler"]["oil-boiler-mk01-legacy"].circuit_wire_max_distance = 14
end

-- TODO: Compost TURD upgrade for sweet tooth has redundant recipes listed - the sweet syrup and a-type molasses are already unlocked via a prerequisite technology
-- TODO: Rename fluids which are gases IRL but liquids in-game or vice versa - hydrogen chloride to hydrochloric acid, acetone, etc
-- TODO: Remove spaces & extra leading zeros from names (e.g. MK 02 -> MK2)
-- TODO: Change gas/oil molten salt recipe icons to use generic gas/oil icons instead of specific versions (the fuels are tied to the machines, not the recipes)
-- TODO: Move code to data-updates.lua where possible to improve convenience for other mods
-- TODO: Merge locale entries for repeated translations

-- Potential balance changes:
-- TODO: Make fluid caravan volume a consistent amount (40k?) instead of 25k or 27.5k due to optional setting (make it based off the outpost volume instead of the volume of py-tank-4000)
-- TODO: Add setting to balance ingredient amounts for some early recipes? - some recipes are weak/strong compared to alternatives (such as auog t1)
-- TODO: Add setting to introduce hard mode recipe balance changes (notably, those which add under-utilized animals to science recipes)
-- TODO: Split "other balance changes" so that those changes which can't be easily undone (substation area, elevated rail support range) are separated
-- TODO: Increase the power production & price of MK1 solar panels (their costs are fair, but they feel weak in terms of power footprint compared to tidals) and improve other turds for data array
-- TODO: Investigate other topics: fusion/nuclear energy, tholins, simik turds, LFR, microwave receiver, bhoddos usage in cottonguts 3

require("prototypes/reorganize-item-groups")
require("prototypes/sort-recipe-unlocks")
require("prototypes/circuit-connections")
require("prototypes/drawing-box-extensions")
require("prototypes/distinct-icons")
require("prototypes/mech-armor")
require("prototypes/faster-recipes")
require("prototypes/energy-changes")
