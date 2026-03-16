-- qwertz 键位兼容
-- 在非 ASCII 模式下，将 qwertz 的 y z 物理键位归一化为 qwerty
local processor = {}

function processor.init(env)
    env.option_name = 'qwertz_layout'
    env.key_map = {
        y = 'z',
        z = 'y',
        Y = 'Z',
        Z = 'Y',
    }
    env._passing = false
end

function processor.func(key, env)
    -- 递归保护：process_key 重入时直接放行
    if env._passing then
        env._passing = false
        return 2
    end

    local context = env.engine.context

    if
        key:release()
        or context:get_option('ascii_mode')
        or not context:get_option(env.option_name)
    then
        return 2
    end

    local repr = key:repr()

    -- 含修饰键时放行（如 Ctrl+Z 等）
    if repr:find('+', 1, true) then
        return 2
    end

    local mapped = env.key_map[repr]
    if not mapped then
        return 2
    end

    -- 用 process_key 将映射后的按键重新送入引擎
    env._passing = true
    env.engine:process_key(KeyEvent(mapped))
    return 1
end

return processor
