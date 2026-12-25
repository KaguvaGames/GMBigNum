{
  "$GMExtension": "",
  "%Name": "GMBigNum",
  "androidactivityinject": null,
  "androidclassname": "GMBigNum",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMBigNum",
  "copyToTargets": -1,
  "description": "2D polygon booleans, offsets and triangles with Clipper2: carve, merge, grow, shrink, outlines, fog of war, vertex buffers",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMBigNum.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____bignum_native_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_parse",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} a\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_parse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_parse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_add",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_sub",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_sub",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_sub",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_mul",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_mul",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_mul",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_div",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_div",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_div",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_mod",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_mod",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_mod",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_pow",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} a\n@param {Real} p\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_pow",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_pow",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_sqrt",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} a\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_sqrt",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_sqrt",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_gcd",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_gcd",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_gcd",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_factorial",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} n\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_factorial",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_factorial",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_cmp",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} b\n@returns {Real}",
          "externalName": "__EXT_NATIVE____bignum_native_cmp",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_cmp",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_format",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} a\n@param {String} sep\n@returns {String}",
          "externalName": "__EXT_NATIVE____bignum_native_format",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_format",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__bignum_native_digits",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} a\n@returns {Real}",
          "externalName": "__EXT_NATIVE____bignum_native_digits",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__bignum_native_digits",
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
          "%Name": "GMBigNum.js",
          "name": "GMBigNum.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMBigNum.dll",
          "name": "GMBigNum.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMBigNum.dylib",
          "name": "libGMBigNum.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMBigNum.so",
          "name": "libGMBigNum.so",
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
      "%Name": "GMBigNum.xcframework",
      "embed": 0,
      "name": "GMBigNum.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMBigNum",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMBigNum",
    "path": "folders/GMBigNum.yy"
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