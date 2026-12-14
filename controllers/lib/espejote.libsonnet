local d = import 'github.com/jsonnet-libs/docsonnet/doc-util/main.libsonnet';

local context = std.extVar('__internal_use_espejote_lib_context');
local trigger = std.extVar('__internal_use_espejote_lib_trigger');
local admissionRequest = std.extVar('__internal_use_espejote_lib_admissionrequest');
local admissionNamespaceObject = std.extVar('__internal_use_espejote_lib_namespace');

local callNative1(func, arg) =
  local native_func = std.native(func);
  if native_func == null then
    error "Native function '%s' not configured" % func
  else
    native_func(arg);

local callNative2(func, arg1, arg2) =
  local native_func = std.native(func);
  if native_func == null then
    error "Native function '%s' not configured" % func
  else
    native_func(arg1, arg2);

local admission = {
  '#admissionRequest': d.fn(
    |||
      `admissionRequest` allows access to the admission request object.
      This object contains information about the request, including the operation, user info, and object.
      Reference: https://pkg.go.dev/k8s.io/api/admission/v1#AdmissionRequest

      This example shows the data contained in an AdmissionReview object for a request to update the scale subresource of an apps/v1 Deployment:

      ```jsonnet
      {
        apiVersion: 'admission.k8s.io/v1',
        kind: 'AdmissionReview',
        request: {
          // Random uid uniquely identifying this admission call
          uid: '705ab4f5-6393-11e8-b7cc-42010a800002',

          // Fully-qualified group/version/kind of the incoming object
          kind: {
            group: 'autoscaling',
            version: 'v1',
            kind: 'Scale',
          },

          // Fully-qualified group/version/kind of the resource being modified
          resource: {
            group: 'apps',
            version: 'v1',
            resource: 'deployments',
          },

          // Subresource, if the request is to a subresource
          subResource: 'scale',

          // Fully-qualified group/version/kind of the incoming object in the original request to the API server
          // This only differs from `kind` if the webhook specified `matchPolicy: Equivalent` and the original
          // request to the API server was converted to a version the webhook registered for
          requestKind: {
            group: 'autoscaling',
            version: 'v1',
            kind: 'Scale',
          },

          // Fully-qualified group/version/kind of the resource being modified in the original request to the API server
          // This only differs from `resource` if the webhook specified `matchPolicy: Equivalent` and the original
          // request to the API server was converted to a version the webhook registered for
          requestResource: {
            group: 'apps',
            version: 'v1',
            resource: 'deployments',
          },

          // Subresource, if the request is to a subresource
          // This only differs from `subResource` if the webhook specified `matchPolicy: Equivalent` and the original
          // request to the API server was converted to a version the webhook registered for
          requestSubResource: 'scale',

          // Name of the resource being modified
          name: 'my-deployment',

          // Namespace of the resource being modified, if the resource is namespaced (or is a Namespace object)
          namespace: 'my-namespace',

          // operation can be CREATE, UPDATE, DELETE, or CONNECT
          operation: 'UPDATE',

          userInfo: {
            // Username of the authenticated user making the request to the API server
            username: 'admin',

            // UID of the authenticated user making the request to the API server
            uid: '014fbff9a07c',

            // Group memberships of the authenticated user making the request to the API server
            groups: [
              'system:authenticated',
              'my-admin-group',
            ],

            // Arbitrary extra info associated with the user making the request to the API server
            // This is populated by the API server authentication layer
            extra: {
              'some-key': [
                'some-value1',
                'some-value2',
              ],
            },
          },

          // object is the new object being admitted. It is null for DELETE operations
          object: {
            apiVersion: 'autoscaling/v1',
            kind: 'Scale',
          },

          // oldObject is the existing object. It is null for CREATE and CONNECT operations
          oldObject: {
            apiVersion: 'autoscaling/v1',
            kind: 'Scale',
          },

          // options contain the options for the operation being admitted, like meta.k8s.io/v1 CreateOptions,
          // UpdateOptions, or DeleteOptions. It is null for CONNECT operations
          options: {
            apiVersion: 'meta.k8s.io/v1',
            kind: 'UpdateOptions',
          },

          // dryRun indicates the API request is running in dry run mode and will not be persisted
          // Webhooks with side effects should avoid actuating those side effects when dryRun is true
          dryRun: false,
        },
      }
      ```
    |||,
  ),
  admissionRequest: function() admissionRequest,

  '#namespaceObject': d.fn(
    |||
      `namespaceObject` allows access to the namespace object that the incoming object belongs to. The value is null for cluster-scoped resources.
      Reference: https://pkg.go.dev/k8s.io/api/core/v1#Namespace
    |||,
  ),
  namespaceObject: function() admissionNamespaceObject,

  '#allowed': d.fn(
    |||
      `allowed` returns an admission response that allows the operation.
      Takes an optional message.
    |||,
    [d.arg('msg', d.T.string, '')],
  ),
  allowed: function(msg='') {
    assert std.isString(msg) : 'msg must be a string, is: %s' % std.manifestJsonMinified(msg),
    allowed: true,
    message: msg,
  },

  '#denied': d.fn(
    |||
      `denied` returns an admission response that denies the operation.
      Takes an optional message.
    |||,
    [d.arg('msg', d.T.string, '')],
  ),
  denied: function(msg='') {
    assert std.isString(msg) : 'msg must be a string, is: %s' % std.manifestJsonMinified(msg),
    allowed: false,
    message: msg,
  },

  '#jsonPatchOp': d.fn(
    |||
      `jsonPatchOp` returns a JSON patch operation.
      The operation is one of: add, remove, replace, move, copy, test.
      The path is a JSON pointer to the location in the object to apply the operation.
      The value is the value to set for add and replace operations.
    |||,
    [
      d.arg('op', d.T.string),
      d.arg('path', d.T.string),
      d.arg('value', d.T.any, null),
    ],
  ),
  jsonPatchOp: function(op, path, value=null) {
    local allowedOPs = ['add', 'remove', 'replace', 'move', 'copy', 'test'],
    assert std.member(allowedOPs, op) : 'op must be one of %s, is: %s' % [std.manifestJsonMinified(allowedOPs), op],
    assert std.isString(path) : 'path must be a string is: %s' % std.manifestJsonMinified(op),
    op: op,
    path: path,
    value: value,
  },

  '#assertPatch': d.fn(
    |||
      `assertPatch` applies a JSON patch to an object and asserts that the patch was successful.
      It expects an array of JSONPatch operations.
      Returns the patch.
    |||,
    [d.arg('msg', d.T.array), d.arg('obj', d.T.object, '#admissionRequest().object')],
  ),
  assertPatch: function(patches, obj=self.admissionRequest().object)
    assert std.isArray(patches) : 'patches must be an array, is: %s' % std.manifestJsonMinified(patches);
    local applied = std.native('__internal_use_espejote_lib_function_apply_json_patch')(obj, patches);
    assert applied[1] == null : 'JSON patch failed: %s' % applied[1];
    patches,

  '#patched': d.fn(
    |||
      `patched` returns an admission response that allows the operation and includes a list of JSON patches.
      The patches should be a list of JSONPatch operations.
      JSONPatch operations can be created using the `#jsonPatchOp()` function.
      The patches are applied in order.
      It is highly recommended to use `#assertPatch()` to test the patches before returning them.
    |||,
    [d.arg('msg', d.T.string), d.arg('patches', d.T.array)],
  ),
  patched: function(msg, patches) {
    assert std.isString(msg) : 'msg must be a string, is: %s' % std.manifestJsonMinified(msg),
    assert std.isArray(patches) : 'patches must be an array, is: %s' % std.manifestJsonMinified(patches),
    allowed: true,
    message: msg,
    patches: patches,
  },
};

local net = {
  '#ipVersion': d.fn(
    |||
      `ipVersion` returns the IP version of the provided address.
      The function expects a single argument, `addr`, which should be a valid IP address string.
      It returns a tuple with two elements.
      The first element is the IP version as a number (4 or 6, 0 for invalid address).
      The second element is `null` if the address is valid, or an error message if the address is invalid.
    |||,
    [d.arg('addr', d.T.string)],
  ),
  ipVersion(addr):: callNative1('ipVersion', addr),

  '#isPrivateIP': d.fn(
    |||
      `isPrivateIP` checks if the provided IP address is a private IP.
      The function expects a single argument, `addr`, which should be a valid IP address string.
      It returns a tuple with two elements.
      The first element is a boolean indicating if the IP is private.
      The second element is `null` if the address is valid, or an error message if the address is invalid.
    |||,
    [d.arg('addr', d.T.string)],
  ),
  isPrivateIP(addr):: callNative1('isPrivateIP', addr),

  '#inCIDR': d.fn(
    |||
      `inCIDR` checks if the provided IP address is within the specified CIDR range.
      The function expects two arguments: `addr` (a valid IP address) and `cidr` (a valid CIDR notation).
      It returns a tuple with two elements.
      The first element is a boolean indicating if the IP is within the CIDR range.
      The second element is `null` if both the address and CIDR are valid, or an error message if either is invalid.
    |||,
    [d.arg('addr', d.T.string), d.arg('cidr', d.T.string)],
  ),
  inCIDR(addr, cidr):: callNative2('inCIDR', addr, cidr),
};

local alpha = {
  '#admission': d.obj(|||
    `admission` contains functions for validating and mutating objects.
  |||),
  admission: admission,
  '#net': d.obj(|||
    `net` contains functions for network-related operations.
  |||),
  net: net,
  '#bcrypt': d.fn(
    |||
      `bcrypt` generates the bcrypt hash for the provided password and salt
      strings.

      The function returns an array with two elements. The first element is
      the bcrypt hash for the passed password and salt. The second element is
      `null` if the native function completed successfully, or a string
      containing the error message if the native function failed.

      Espejote implements the `bcrypt` native function using a vendored copy
      of `golang.org/x/crypto/bcrypt`. In contrast to the upstream library,
      the vendored copy requires an user-supplied salt. This ensures that
      calling the function with the same inputs will result in the same output
      on every template evaluation.

      Currently the native function uses the library's DefaultCost when
      computing the bcrypt hash.

      Example ManagedResource template:

      ```
      local esp = import 'espejote.libsonnet';

      local users =
        local user_ctx = esp.context().users;
        // ... context validation omitted ...
        // assumption: data.users of the secret in the context has shape
        // {
        //   username: password,
        //   ...
        // }
        std.parseJson(std.base64Decode(user_ctx[0].data.users));

      // Espejote registers the native function to return a tuple which
      // contains the return value as the first element and the native
      // function's error (if any) as the second element. For this example, we
      // simply make any errors returned by the native function hard template
      // errors, but in some cases the template may want to do something else
      // instead.
      local bcrypt_err(password, salt) =
        local bhash = esp.ALPHA.bcrypt(password, salt);
        if bhash[1] != null then
          error bhash[1]
        else
          bhash[0];

      local entries = [
        // This example uses the last 16 bytes of the user name's sha256 hash
        // as the salt, which ensures that we generate a stable bcrypt hash
        // for the same username. Note that this reduces the security of the
        // bcrypt hash significantly, since an attacker could now determine
        // the salt from a leaked (or known) username.
        // For better security, random salts for each user should be provided
        // through an Espejote context.
        '%s:%s' % [ u, bcrypt_err(users[u], std.sha256(u)[-16:]) ]
        for u in std.objectFields(users)
      ];

      {
        apiVersion: 'v1',
        kind: 'Secret',
        metadata: {
          name: 'htpasswd',
        },
        stringData: {
          htpasswd: std.join('\n', entries),
        },
      }
      ```
    |||,
    [
      d.arg('password', d.T.string, null),
      d.arg('salt', d.T.string, null),
    ]
  ),
  bcrypt(password, salt)::
    callNative2('bcrypt', password, salt),
};

{
  '#': d.pkg(
    name='espejote',
    url='espejote.libsonnet',
    help='`espejote` implements accessors for espejote features.',
  ),

  '#ALPHA': d.obj(|||
    `ALPHA` is where future features are tested.
    These features are not yet stable and may change in the future, even without a major version bump.
  |||),
  ALPHA: alpha,

  '#triggerName': d.fn(|||
    Returns the name of the trigger that caused the template to be called or null if unknown
  |||),
  triggerName: function() std.get(trigger, 'name'),

  '#triggerData': d.fn(|||
    Gets data added to the trigger by the controller.
    Currently only available for WatchResource triggers.
    WatchResource triggers add the full object that triggered the template to the trigger data under the key `resource` and
    the raw trigger event - a flat dictionary consisting of `apiVersion`, `kind`, `name`, and `namespace` - under the key `resourceEvent`.
    The `resource` object might be null if the object was deleted and can't be retrieved.
  |||),
  triggerData: function() std.get(trigger, 'data'),

  '#context': d.fn(|||
    Gets the context object. Always a non-null object with the `context[].name` value as keys.
  |||),
  context: function() context,

  '#markForDelete': d.fn(
    |||
      Marks an object for deletion.
      The object will be deleted by the controller.
      NotFound errors are ignored.
      Deletion options can be passed as optional arguments:
      - gracePeriodSeconds: number, the grace period for the deletion
      - propagationPolicy: string, the deletion propagation policy (Background, Foreground, Orphan)
      - preconditionUID: string, the UID of the object that must match for deletion
      - preconditionResourceVersion: string, the resource version of the object that must match for deletion

      ```jsonnet
      esp.markForDelete({
        apiVersion: 'v1',
        kind: 'ConfigMap',
        metadata: {
          name: 'cm-to-delete',
          namespace: 'target-namespace',
        },
      })
      ```
    |||,
    [
      d.arg('obj', d.T.object),
      d.arg('gracePeriodSeconds', d.T.number, null),
      d.arg('propagationPolicy', d.T.string, null),
      d.arg('preconditionUID', d.T.string, null),
      d.arg('preconditionResourceVersion', d.T.string, null),
    ],
  ),
  markForDelete:
    function(
      obj,
      gracePeriodSeconds=null,
      propagationPolicy=null,
      preconditionUID=null,
      preconditionResourceVersion=null,
    ) obj {
      local allowedDeletionPropagations = [null, 'Background', 'Foreground', 'Orphan'],
      assert std.member(allowedDeletionPropagations, propagationPolicy) : 'propagationPolicy must be one of %s, is: %s' % [std.manifestJsonMinified(allowedDeletionPropagations), propagationPolicy],
      __internal_use_espejote_lib_deletion: std.prune({
        delete: true,
        gracePeriodSeconds: gracePeriodSeconds,
        propagationPolicy: propagationPolicy,
        preconditionUID: preconditionUID,
        preconditionResourceVersion: preconditionResourceVersion,
      }),
    },

  '#applyOptions': d.fn(
    |||
      `applyOptions` allows configuring apply options for an object.
      These options override the `spec.applyOptions` fields of the managed resource.

      The options are used by the controller to determine how to apply the object.
      The options are:
      - fieldManager: string, the field manager to use when applying the ManagedResource.
        If not set, the field manager is set to the name of the resource with `managed-resource` prefix
      - fieldManagerSuffix: string, a suffix to append to the field manager.
        This is useful if different code paths in the template apply differing parts of a resource.
      - force: boolean, is going to "force" Apply requests.
        It means user will re-acquire conflicting fields owned by other people.
      - (DEPRECATED) fieldValidation: string, instructs the managed resource on how to handle
        objects containing unknown or duplicate fields.
        Server side apply always uses strict validation, this field is ignored.
      - subResource: string, allows patching sub-resources. A commonly used sub-resource is `status`.
        See the example for approving a CSR.
      ```jsonnet
      esp.applyOptions(
        {
          apiVersion: 'v1',
          kind: 'ConfigMap',
          metadata: {
            name: 'cm-to-apply-options',
            namespace: 'target-namespace',
            annotations: {
              'my.tool/status': 'Success',
            },
          },
        },
        fieldManagerSuffix=':status-reporter',
      )

      esp.applyOptions(
        {
          apiVersion: 'certificates.k8s.io/v1',
          kind: 'CertificateSigningRequest',
          metadata: {
            name: 'node-xxx',
          },
          status: {
            conditions: [{
              message: 'Approved by espejote',
              reason: 'ApprovedByMyEspejotePolicy',
              type: 'Approved',
              status: 'True',
            }],
          },
        },
        subResource='approval',
      )
      ```
    |||,
    [
      d.arg('obj', d.T.object),
      d.arg('fieldManager', d.T.string, null),
      d.arg('fieldManagerSuffix', d.T.string, null),
      d.arg('force', d.T.boolean, null),
      d.arg('fieldValidation', d.T.string, null),
      d.arg('subResource', d.T.string, null),
    ],
  ),
  applyOptions:
    function(
      obj,
      fieldManager=null,
      fieldManagerSuffix=null,
      force=null,
      fieldValidation=null,
      subResource=null,
    ) obj {
      __internal_use_espejote_lib_apply_options: std.prune({
        fieldManager: fieldManager,
        fieldManagerSuffix: fieldManagerSuffix,
        force: force,
        subResource: subResource,
      }),
    },

  '#applyGroup': d.fn(
    |||
      `applyGroup` allows configuring a group of apply and delete operations.
      Groups can be deeply nested.
      Returning an array from the template is like returning a group without any options.
      Groups inherit the options of their parent group unless they override them.

      Currently the only supported option is `errorPolicy` which controls how errors are handled when applying the group.
      The options are:
      - errorPolicy: string, controls how errors are handled when applying the group.
        Valid values are:
        - Continue: continue applying the remaining objects in the group if an error occurs.
        - Abort: stop applying the remaining objects in the group if an error occurs.
        Defaults to "Continue".

      ```jsonnet
      local esp = import 'espejote.libsonnet';

      local abortGroup = function(objs) esp.applyGroup(objs, errorPolicy='Abort');

      local manageResourceFromCM = function(cm)
        if inDelete(cm) then
          // Remove finalizer only if cleanup succeeds
          abortGroup([
            cleanup(cm),
            removeFinalizer(cm),
          ])
        else
          // Only start managing the resource after adding the finalizer was successful
          abortGroup([
            applyFinalizer(cm),
            resource(cm),
          ]);

      // Groups are allowed to be deeply nested and an array is a valid group without any options.
      // The default error policy is 'Continue' which we want here to keep managing other resources
      // even if one sub-group fails.
      [
        manageResourceFromCM(child)
        for child in esp.context().configmaps
      ]
      ```
    |||,
    [
      d.arg('objs', d.T.array),
      d.arg('errorPolicy', d.T.string, ''),
    ],
  ),
  applyGroup:
    function(
      objs,
      errorPolicy='',
    )
      if errorPolicy != null && errorPolicy != '' then
        [
          {
            local allowedErrorPolicies = ['Continue', 'Abort'],
            assert std.member(allowedErrorPolicies, errorPolicy) : 'errorPolicy must be one of %s, is: %s' % [std.manifestJsonMinified(allowedErrorPolicies), errorPolicy],

            apiVersion: 'internal.espejote.io/v1',
            kind: 'ApplyGroupConfig',
            spec: {
              errorPolicy: errorPolicy,
            },
          },
        ] + objs
      else
        objs,
}
