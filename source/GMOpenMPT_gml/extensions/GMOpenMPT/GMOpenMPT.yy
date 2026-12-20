{
  "$GMExtension": "",
  "%Name": "GMOpenMPT",
  "androidactivityinject": null,
  "androidclassname": "GMOpenMPT",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMOpenMPT",
  "copyToTargets": -1,
  "description": "Tracker music (.mod .xm .it .s3m .mptm...) on libopenmpt",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMOpenMPT.ext",
      "final": "openmpt_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_library_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_library_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_library_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_preferred_rate",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_preferred_rate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_preferred_rate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_extensions",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_extensions",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_extensions",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_probe",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_probe",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_probe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} song\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} song\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} song\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_get_message",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} song\n@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_get_message",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_get_message",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_get_warnings",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} song\n@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_get_warnings",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_get_warnings",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_get_name",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} kind\n@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_find_name",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} song\n@param {Real} kind\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_find_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_find_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_select_subsong",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} subsong\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_select_subsong",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_select_subsong",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_order_pattern",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} order\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_order_pattern",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_order_pattern",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_pattern_rows",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} pattern\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_pattern_rows",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_pattern_rows",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_cell",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_cell",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_cell",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_pattern_text",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} pattern\n@returns {String}",
          "externalName": "__EXT_NATIVE__openmpt_pattern_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_pattern_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_time_at",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} order\n@param {Real} row\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_time_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_time_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_set_option",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_set_option",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_set_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_get_option",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} option\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_get_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_render",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_render",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_sync",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} frames\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_sync",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_sync",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_drop_pending",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} song\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_drop_pending",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_drop_pending",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_on_event",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_on_event",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_on_event",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} song\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_seek",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_seek",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_seek",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_seek_order",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} order\n@param {Real} row\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_seek_order",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_seek_order",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_jump",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_jump",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_jump",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_channel_volume",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_channel_volume",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_channel_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_channel_mute",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_channel_mute",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_channel_mute",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_channel_pan",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_channel_pan",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_channel_pan",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_channel",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} channel\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_channel",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_channel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_channel_level",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_channel_level",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_channel_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_levels",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_levels",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_levels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_instrument_volume",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_instrument_volume",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_instrument_volume",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_instrument_mute",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_instrument_mute",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_instrument_mute",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_instrument_pan",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_instrument_pan",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_instrument_pan",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_get_instrument",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} instrument\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_get_instrument",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_get_instrument",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_note_play",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_play",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_note_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_note_set",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} id\n@param {Real} volume\n@param {Real} pan\n@param {Real} semitones\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_note_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_note_off",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} id\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_note_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_note_fade",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} id\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_fade",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_note_fade",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_note_stop",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} id\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_note_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "openmpt_note_playing",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} song\n@param {Real} id\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_playing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "openmpt_note_playing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__openmpt_note_render",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__openmpt_note_render",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__openmpt_note_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMOpenMPT_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMOpenMPT_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMOpenMPT_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMOpenMPT_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMOpenMPT_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMOpenMPT_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMOpenMPT.js",
          "name": "GMOpenMPT.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMOpenMPT.dll",
          "name": "GMOpenMPT.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMOpenMPT.dylib",
          "name": "libGMOpenMPT.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMOpenMPT.so",
          "name": "libGMOpenMPT.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMOpenMPT.xcframework",
      "embed": 0,
      "name": "GMOpenMPT.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMOpenMPT",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMOpenMPT",
    "path": "folders/GMOpenMPT.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}