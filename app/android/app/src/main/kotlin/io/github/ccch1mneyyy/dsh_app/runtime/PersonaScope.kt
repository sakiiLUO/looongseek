package io.github.ccch1mneyyy.dsh_app.runtime

import android.content.Context

/**
 * Where the distilled persona may speak (`persona_scope` in the app's settings).
 *
 * The value is written by Flutter (shared_preferences) and read here when the
 * managed AGENTS.md is rewritten at engine start: only [GLOBAL] puts the persona
 * into every conversation. [COMPANION] leaves AGENTS.md without it and the
 * companion room appends it to its own persona instead.
 */
object PersonaScope {
    const val GLOBAL = "global"
    const val COMPANION = "companion"
    const val OFF = "off"

    private const val PREFS = "FlutterSharedPreferences"
    private const val KEY = "flutter.persona_scope"

    fun read(context: Context): String = try {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, GLOBAL) ?: GLOBAL
    } catch (_: Exception) {
        GLOBAL
    }
}
