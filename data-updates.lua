--- data-updates.lua

local function adjust_recipes(recipe_changes)
    for name,infos in pairs(recipe_changes) do
        local recipe = data.raw.recipe[name]
        if recipe then
            for _,info in pairs(infos) do
                if info.ing then
                    for i,ingredient in pairs(recipe.ingredients) do
                        if ingredient.name == info.ing or info.ing == "any" then
                            recipe.ingredients[i].amount = math.floor(recipe.ingredients[i].amount * info.mult)
                        end
                    end
                elseif info.res or info.prob then
                    for i,result in pairs(recipe.results) do
                        if result.name == info.res then
                            recipe.results[i].amount = math.floor(recipe.results[i].amount * info.mult)
                            if info.res == "biomass" and #recipe.ingredients == 1 and #recipe.results == 1 then
                                local kind = recipe.ingredients[1].type
                                local thing = recipe.ingredients[1].name
                                local val = {"", math.floor(10*(recipe.results[1].amount / recipe.ingredients[1].amount))/10 .. " [item=biomass]"}
                                if data.raw[kind][thing] and data.raw[kind][thing].custom_tooltip_fields then
                                    data.raw[kind][thing].custom_tooltip_fields[1].value = val
                                elseif data.raw.module[thing] and data.raw.module[thing].custom_tooltip_fields then
                                    data.raw.module[thing].custom_tooltip_fields[1].value = val
                                elseif data.raw.module[thing] then
                                    data.raw.module[thing].custom_tooltip_fields = {{name={"item-description.compost-amount"}, value=val}}
                                end
                            end
                        end
                        if result.name == info.prob and recipe.results[i].independent_probability < 1 then
                            recipe.results[i].independent_probability = math.min(recipe.results[i].independent_probability * info.mult, 1)
                        end
                    end
                end
            end
        end
    end
end

if settings.startup["pysimple-power"].value then -- "rebalance power generation"
    local recipe_changes = {
        ["biomass-molten-salt-01"] = {{ing="biocrud", mult=2}},
        ["biomass-molten-salt-02"] = {{ing="biocrud", mult=2}},
        ["biomass-molten-salt-03"] = {{ing="biocrud", mult=2}},
        ["biomass-molten-salt-04"] = {{ing="biocrud", mult=2}},
        ["moonshine-fueloil-pressing-1"] = {{res="fuel-oil", mult=0.5}},
        ["stripped-distillate-to-fuel-oil"] = {{res="fuel-oil", mult=0.8}},
    }
    adjust_recipes(recipe_changes)
    if data.raw.accumulator["accumulator"] then
        data.raw.accumulator["accumulator"].energy_source.input_flow_limit = "3MW"
        data.raw.accumulator["accumulator"].energy_source.output_flow_limit = "3MW"
    end
    local powerplant_changes = {
        ["py-coal-powerplant-mk0"] = { effects = {"speed", "pollution"}},
        ["py-biomass-powerplant-mk0"] = {energy = {8, 20, 30, 40}, effects = {"speed", "pollution"}},
        ["py-oil-powerplant-mk0"] = {energy = {5, 10, 15, 20}, effects = {"speed", "pollution"}},
        ["py-gas-powerplant-mk0"] = {energy = {2.5, 5, 7.5, 10}, effects = {"speed", "pollution"}},
    }
    for name,infos in pairs(powerplant_changes) do
        for i=1,4,1 do
            if data.raw["assembling-machine"][name..i] then
                if infos.energy then
                    data.raw["assembling-machine"][name..i].energy_usage = infos.energy[i] .. "MW"
                end
                data.raw["assembling-machine"][name..i].allowed_effects = infos.effects
            end
        end
    end
    local auogs = {["module"] = {"auog", "auog-mk02", "auog-mk03", "auog-mk04"}, ["item"] = {"charged-auog"}}
    for kind,names in pairs(auogs) do
        for _,auog in pairs(names) do
            if data.raw[kind][auog] then
                data.raw[kind][auog].fuel_value = util.parse_energy(data.raw[kind][auog].fuel_value) * 60 * 2 .. "W"
            end
        end
    end
end

if settings.startup["pysimple-biomass"].value then -- "rebalance biomass"
    local recipe_changes = {
        ["biomass-raw-fiber"] = {{ing="any", mult=6}, {res="biomass", mult=30/3}},
        ["biomass-fiber"] = {{ing="any", mult=3}, {res="biomass", mult=30/3}},
        ["biomass-cellulose"] = {{ing="any", mult=2}, {res="biomass", mult=20/4}},
        ["biomass-agar"] = {{ing="any", mult=2}, {res="biomass", mult=10/3}},
        ["biomass-micro-fiber"] = {{res="biomass", mult=10/4}},
        ["biomass-petri-dish"] = {{res="biomass", mult=5}},
        ["biomass-petri-dish-bacteria"] = {{ing="any", mult=2}, {res="biomass", mult=10}},
        ["biomass-tree-mk01"] = {{ing="any", mult=2}, {res="biomass", mult=30/15}},
        ["biomass-sap-tree"] = {{res="biomass", mult=25/15}},
        ["biomass-sap-tree-mk02"] = {{res="biomass", mult=25/15}},
        ["biomass-blood-meal"] = {{res="biomass", mult=3}},
        ["biomass-cocoon"] = {{res="biomass", mult=10}},
        ["biomass-tuuphra"] = {{ing="any", mult=2}, {res="biomass", mult=16/5}},
        ["biomass-myoglobin"] = {{res="biomass", mult=10}},
        ["biomass-adrenal-cortex"] = {{res="biomass", mult=3}},
        ["biomass-rennea"] = {{ing="any", mult=3/5}, {res="biomass", mult=45/10}},
        ["biomass-rennea-mk02"] = {{ing="any", mult=3}, {res="biomass", mult=45}},
        ["biomass-rennea-mk03"] = {{ing="any", mult=3}, {res="biomass", mult=45}},
        ["biomass-rennea-mk04"] = {{ing="any", mult=3}, {res="biomass", mult=45}},
        ["biomass-ralesia"] = {{res="biomass", mult=15/2}},
        ["biomass-ralesia-mk02"] = {{ing="any", mult=5}, {res="biomass", mult=15/2}},
        ["biomass-ralesia-mk03"] = {{ing="any", mult=5}, {res="biomass", mult=15/2}},
        ["biomass-ralesia-mk04"] = {{ing="any", mult=5}, {res="biomass", mult=15/2}},
        ["biomass-ralesia-seeds"] = {{res="biomass", mult=6/4}},
        ["biomass-ralesia-powder"] = {{res="biomass", mult=2}},
        ["biomass-yaedols"] = {{res="biomass", mult=4}},
        ["biomass-yaedols-mk02"] = {{res="biomass", mult=40/20}},
        ["biomass-yaedols-mk03"] = {{res="biomass", mult=40/30}},
        ["biomass-navens"] = {{ing="any", mult=2}, {res="biomass", mult=26/10}},
        ["biomass-navens-mk02"] = {{ing="any", mult=2}, {res="biomass", mult=26/10}},
        ["biomass-navens-mk03"] = {{ing="any", mult=2}, {res="biomass", mult=26/10}},
        ["biomass-navens-mk04"] = {{ing="any", mult=2}, {res="biomass", mult=26/10}},
        ["biomass-cridren-seeds"] = {{res="biomass", mult=10}},
        ["biomass-guar"] = {{ing="any", mult=1/3}, {res="biomass", mult=12/16}},
        ["biomass-guar-seeds"] = {{ing="guar-seeds", mult=0.1}, {res="biomass", mult=10/8}},
        ["biomass-guar-gum"] = {{ing="any", mult=0.1}, {res="biomass", mult=2}},
        ["biomass-yotoi-seeds"] = {{ing="any", mult=0.5}, {res="biomass", mult=1}},
        ["biomass-yotoi-fruit"] = {{ing="any", mult=3}, {res="biomass", mult=9/3}},
        ["biomass-seeds-extract-01"] = {{res="biomass", mult=30/5}},
        ["biomass-syrup-01"] = {{res="biomass", mult=20/7}},
        ["biomass-psc"] = {{res="biomass", mult=20/5}},
        ["biomass-shell"] = {{res="biomass", mult=3}},
        ["biomass-fetal-serum"] = {{res="biomass", mult=10/4}},
        ["biomass-a-molasse"] = {{res="biomass", mult=15/12}},
        ["biomass-sweet-syrup"] = {{res="biomass", mult=10/8}},
        ["biomass-flavonoids"] = {{res="biomass", mult=25/15}},
        ["biomass-fungal-substrate"] = {{res="biomass", mult=6/4}},
        ["biomass-fungal-substrate-02"] = {{ing="any", mult=2}, {res="biomass", mult=2}},
        ["biomass-fungal-substrate-03"] = {{res="biomass", mult=12/6}},
        ["biomass-xyhiphoe-cub"] = {{res="biomass", mult=5}},
        ["biomass-cottongut-pup"] = {{ing="any", mult=0.1}, {res="biomass", mult=5/3}},
        ["biomass-cottongut"] = {{ing="any", mult=0.1}, {res="biomass", mult=10/5}},
        ["biomass-cottongut-mk01"] = {{res="biomass", mult=10/5}},
        ["biomass-blood-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-bone-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-brain-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-fat-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-guts-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-meat-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-skin-cottongut"] = {{ing="any", mult=0.2}, {res="biomass", mult=10/5}},
        ["biomass-yotoi"] = {{ing="any", mult=2}, {res="biomass", mult=30/15}},
        ["biomass-yotoi-mk02"] = {{ing="any", mult=2}, {res="biomass", mult=50/25}},
        ["biomass-yotoi-mk03"] = {{ing="any", mult=2}, {res="biomass", mult=70/35}},
        ["biomass-yotoi-mk04"] = {{ing="any", mult=2}, {res="biomass", mult=90/45}},
        ["biomass-wood-seedling"] = {{ing="any", mult=0.5}, {res="biomass", mult=15/10}},
        ["biomass-wood-seedling-mk02"] = {{res="biomass", mult=30/20}},
        ["biomass-moondrop-mk02"] = {{res="biomass", mult=35}},
        ["biomass-moondrop-mk03"] = {{res="biomass", mult=35}},
        ["biomass-moondrop-mk04"] = {{res="biomass", mult=35}},
        ["biomass-moondrop-diesel"] = {{ing="any", mult=2}, {res="biomass", mult=15}},
        ["biomass-moondrop-fueloil"] = {{ing="any", mult=2}, {res="biomass", mult=15}},
        ["biomass-moondrop-gas"] = {{ing="any", mult=2}, {res="biomass", mult=15}},
        ["biomass-moondrop-kerosene"] = {{ing="any", mult=2}, {res="biomass", mult=15}},
        ["biomass-blood-arqad"] = {{res="biomass", mult=10/5}},
        ["biomass-chitin-arqad"] = {{res="biomass", mult=10/5}},
        ["biomass-guts-arqad"] = {{res="biomass", mult=10/5}},
        ["biomass-meat-arqad"] = {{res="biomass", mult=10/5}},
        ["biomass-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-blood-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-bone-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-brain-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-guts-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-meat-caged-dingrits"] = {{res="biomass", mult=20/15}},
        ["biomass-blood-vonix"] = {{res="biomass", mult=40/30}},
        ["biomass-brain-vonix"] = {{res="biomass", mult=40/30}},
        ["biomass-fat-vonix"] = {{res="biomass", mult=40/30}},
        ["biomass-guts-vonix"] = {{res="biomass", mult=40/30}},
        ["biomass-meat-vonix"] = {{res="biomass", mult=40/30}},
        ["biomass-skin-vonix"] = {{res="biomass", mult=40/30}},
        -- Note: Py hard mode removes composting recipes for animal slaughter products, spores, sap, sap seeds, xenogenic cells, pluripotent stem cells
        --       and reduces the effectiveness of several composting recipes, notably logs, wood, and kicalk
    }
    adjust_recipes(recipe_changes)
end

if settings.startup["pysimple-turds"].value then -- "rebalance TURDs"
    local recipe_changes = {
        ["zogna-bacteria-darkness"] = {{res="zogna-bacteria", mult=1.1}},
        ["log3-cheap"] = {{ing="ash", mult=4/3}},
        ["log6-cheap"] = {{ing="ash", mult=4/3}},
        ["fish-hydrolysate-cooling"] = {{res="fish-hydrolysate", mult=2}},
        ["breed-fish-egg-1-doused"] = {{res="fish-oil", mult=4}},
        ["breed-fish-egg-2-doused"] = {{res="fish-oil", mult=4}, {res="fish-hydrolysate", mult=4}},
        ["breed-fish-egg-3-doused"] = {{res="fish-oil", mult=4}, {res="fish-hydrolysate", mult=4}, {res="fishmeal", mult=4}},
        ["breed-fish-egg-4-doused"] = {{res="fish-oil", mult=4}, {res="fish-hydrolysate", mult=4}, {res="fishmeal", mult=4}, {res="fish-emulsion", mult=4}},
        ["seaweed-1-dry"] = {{res="seaweed", mult=1.2}},
        ["seaweed-2-dry"] = {{res="seaweed", mult=1.2}},
        ["seaweed-3-dry"] = {{res="seaweed", mult=1.2}},
        ["seaweed-4-dry"] = {{res="seaweed", mult=1.2}},
        ["seaweed-5-dry"] = {{res="seaweed", mult=1.2}},
        ["ash-sap"] = {{ing="saps", mult=0.5}},
        ["py-science-pack-1-turd"] = {{res="py-science-pack-1", mult=2.4}},
        ["py-science-pack-2-turd"] = {{res="py-science-pack-2", mult=1.5}},
    }
    adjust_recipes(recipe_changes)
    -- TODO: Make laser cutting turd for slaughterhouses provide +10-20% brains instead of +5%?
    -- TODO: Multiply outputs (or divide inputs) of knowledge transfer turd for creature chamber?
    -- TODO: Increase speed of creature chambers for neural fusion turd?
    -- TODO: Consider a breaking change for moss coarse substrate re-vitalization turd which grants bonus speed and makes all recipes require coarse fraction but has the first 2-3 produce less than they require
    -- TODO: Add notes to descriptions similar to how speed multipliers are shown
    if data.raw.module["self-generation-module-mk01"] then
        data.raw.module["self-generation-module-mk01"].effect.productivity = 1
        data.raw.module["self-generation-module-mk02"].effect.productivity = 1
        data.raw.module["self-generation-module-mk03"].effect.productivity = 1
        data.raw.module["self-generation-module-mk04"].effect.productivity = 1
    end
    if data.raw.module["py-sawblade-module-mk01"] then
        data.raw.module["py-sawblade-module-mk01"].effect.productivity = 0.02
        data.raw.module["py-sawblade-module-mk02"].effect.productivity = 0.03
        data.raw.module["py-sawblade-module-mk03"].effect.productivity = 0.04
        data.raw.module["py-sawblade-module-mk04"].effect.productivity = 0.05
    end
    if data.raw.module["exoenzymes-module"] then
        data.raw.module["exoenzymes-module"].effect.consumption = 0.2
    end

    local recipe_speed_multipliers = {
        ["fiber-dry-storage"] = 2.5,
        ["ash-sap"] = 4,
        {names={"ulric-1-manure", "ulric-2-manure", "ulric-3-manure", "ulric-4-manure"}, mult=1.2},
        ["xyhiphoe-single"] = 3,
        ["high-distillate-to-anthracene-oil"] = 2,
        {names={"quantum-dots-folding-1", "quantum-dots-folding-2", "quantum-dots-folding-3", "quantum-dots-folding-4"}, mult=10},
        -- Note: faster.recipes.lua contains changes for the "reuse water" vrauk turd
    }
    --- Multiplies the speed of a recipe and adds the multiplier to its description
    function multiply_recipe_speed(name, mult)
        local recipe = data.raw.recipe[name]
        if recipe then
            if recipe.energy_required then
                recipe.energy_required = recipe.energy_required / mult
                py.add_to_description(recipe, nil, {"description.pysimple-speed-mult", "×"..mult})
            end
        end
    end
    -- Increases speeds for recipes according to the above table
    for name,info in pairs(recipe_speed_multipliers) do
        if type(info) == "number" then
            multiply_recipe_speed(name, info)
        else
            for _,name in pairs(info.names) do
                multiply_recipe_speed(name, info.mult)
            end
        end
    end
end

if settings.startup["pysimple-misc"].value then -- "other balance changes"
    local recipe_changes = {
        ["saline-water"] = {{ing="stone", mult=2}, {ing="water", mult=2}, {res="water-saline", mult=2}},
        ["gravel-saline-water"] = {{ing="water", mult=2}, {res="water-saline", mult=2}},
        ["sand-void-glass"] = {{ing="sand", mult=0.4}},
        ["workers-food"] = {{res="workers-food", mult=3}},
        ["iron-slime"] = {{res="iron-slime", mult=5}},
        ["chitin-void"] = {{res="carbolic-oil", mult=2}, {res="naphthalene-oil", mult=2}},
        ["chitin-to-geothermal-water"] = {{res="geothermal-water", mult=4}},
        ["hcl-from-guts"] = {{res="hydrogen-chloride", mult=2}},
        ["anthraquinone-from-naphthalene"] = {{ing="vanadium-oxide", mult=0.5}, {ing="naphthalene-oil", mult=0.5}},
        ["sb-oxide-02"] = {{ing="sb-pulp-02", mult=0.8}},
        ["minor-extract-gas-from-coalbed-3"] = {{ing="oxygen", mult=0.2}},
        ["extract-gas-from-coalbed-3"] = {{ing="oxygen", mult=0.2}},
        ["extract-gas-from-coalbed-4"] = {{ing="oxygen", mult=0.2}},
        ["coalbed-gas-to-co2"] = {{ing="hot-air", mult=0.2}},
        ["coalbed-gas-to-hydrogen"] = {{ing="hot-air", mult=0.2}},
        ["coalbed-gas-to-syngas"] = {{ing="hot-air", mult=0.2}},
        ["coalbed-gas-to-acidgas"] = {{ing="hot-air", mult=0.2}},
        ["coalbed-gas-to-refsyngas"] = {{ing="hot-air", mult=1/3}},
        ["full-render-phagnots"] = {{res="gas-bladder", mult=2}},
        ["full-render-phagnots-lard"] = {{res="gas-bladder", mult=2}},
        ["full-render-phagnots-laser"] = {{res="gas-bladder", mult=2}},
        ["full-render-phagnots-music"] = {{res="gas-bladder", mult=2}},
        ["ex-gut-phag"] = {{res="gas-bladder", mult=2}},
        ["plutonium-shuffle-4"] = {{ing="plutonium-peroxide", mult=1/7}},
        ["plutonium-shuffle-1"] = {{ing="plutonium-peroxide", mult=3/35}},
        ["plutonium-shuffle-3"] = {{ing="plutonium-peroxide", mult=3/35}},
        ["tier-5-chromite-sand"] = {{res="chromite-sand", mult=2}},
        ["tier-4-chromite-sand"] = {{res="chromite-sand", mult=2}},
        ["coarse-to-coal"] = {{res="coal", mult=4}},
        ["thickened-coal-fines"] = {{res="coal", mult=4}},
        ["coal-pulp-05"] = {{res="coal", mult=3}},
        ["coal-pulp-05-refining"] = {{res="coal", mult=3}},
        ["filter-coal-pulp-01"] = {{res="coal", mult=3}},
    }
    adjust_recipes(recipe_changes)
    if data.raw.recipe["saline-water"] then
        data.raw.recipe["saline-water"].energy_required = 40
        data.raw.recipe["gravel-saline-water"].energy_required = 40
    end
    if data.raw.item["workers-food"] then
        data.raw.item["workers-food"].stack_size = 40
        data.raw.item["workers-food-02"].stack_size = 20
        data.raw.item["workers-food-03"].stack_size = 20
    end

    if data.raw["electric-pole"]["substation"] and data.raw["electric-pole"]["substation"].supply_area_distance < 14 then
        data.raw["electric-pole"]["substation"].supply_area_distance = 14
    end
    if data.raw["electric-pole"]["substation"] and data.raw["electric-pole"]["substation"].maximum_wire_distance < 28 then
        data.raw["electric-pole"]["substation"].maximum_wire_distance = 28
    end

    if data.raw["rail-support"] and data.raw["rail-support"]["rail-support"] and data.raw["rail-support"]["rail-support"].support_range < 15 then
        data.raw["rail-support"]["rail-support"].support_range = 15
    end
    if data.raw["rail-ramp"] and data.raw["rail-ramp"]["rail-ramp"] and data.raw["rail-ramp"]["rail-ramp"].support_range < 13 then
        data.raw["rail-ramp"]["rail-ramp"].support_range = 13
    end
    if data.raw["rail-ramp"] and data.raw["rail-ramp"]["dummy-rail-ramp"] and data.raw["rail-ramp"]["dummy-rail-ramp"].support_range < 13 then
        data.raw["rail-ramp"]["dummy-rail-ramp"].support_range = 13
    end

    if data.raw["pipe-to-ground"]["pipe-to-ground"] and data.raw["pipe-to-ground"]["niobium-pipe-to-ground"] and data.raw["pipe-to-ground"]["ht-pipes-to-ground"] then
        data:extend({
            {
                type = "recipe",
                name = "niobium-pipe-to-ground-upgrading",
                enabled = false,
                energy_required = 4,
                crafting_categories = {"crafting"},
                ingredients = {
                    { type = "item", name = "pipe-to-ground", amount = 2 },
                    { type = "item", name = "niobium-plate", amount = 5 },
                },
                results = {
                    { type = "item", name = "niobium-pipe-to-ground", amount = 2 }
                }
            },
            {
                type = "recipe",
                name = "ht-pipe-to-ground-upgrading",
                enabled = false,
                energy_required = 4,
                crafting_categories = {"crafting"},
                ingredients = {
                    { type = "item", name = "niobium-pipe-to-ground", amount = 2 },
                    { type = "item", name = "titanium-plate", amount = 3 },
                    { type = "item", name = "plastic-bar", amount = 3 },
                    { type = "item", name = "rubber", amount = 13 },
                },
                results = {
                    { type = "item", name = "ht-pipes-to-ground", amount = 2 }
                }
            },
        })
        table.insert( data.raw.technology["niobium"].effects, {type = "unlock-recipe", recipe = "niobium-pipe-to-ground-upgrading"} )
        table.insert( data.raw.technology["coal-processing-3"].effects, {type = "unlock-recipe", recipe = "ht-pipe-to-ground-upgrading"} )
    end
end
