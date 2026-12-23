//
//  Generated code. Do not modify.
//  source: platform/v1/identity_admin.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity_admin.pb.dart" as platformv1identity_admin;

/// AccountAdminService is the admin surface for AOID identity lifecycle:
/// accounts, groups, roles, entitlements, and tenants. All RPCs are mTLS-only
/// and require an authenticated admin actor (super_admin or tenant_admin).
/// Tenant scoping (enforced by server.NewTenantScopeInterceptor):
///   - Every mutating request carries tenant_id as field 1.
///   - Super admins may target any tenant (including uuid.Nil for tenant ops).
///   - Tenant admins are rejected at the request boundary when tenant_id
///     does not match their bound tenant.
/// Audit emission: every successful mutation emits a platform/audit.Event
/// with the action constants added in TRD 02-03 (identity.*).
/// See AOID .planning/objectives/02-account-model-admin-lifecycle/ for the
/// design backing this contract.
/// -------------------------- Accounts (LIFE-01/02/03/05/08, MGMT-08) -----
abstract final class AccountAdminService {
  /// Fully-qualified name of the AccountAdminService service.
  static const name = 'platform.v1.AccountAdminService';

  /// ProvisionAccount creates a human user account.
  static const provisionAccount = connect.Spec(
    '/$name/ProvisionAccount',
    connect.StreamType.unary,
    platformv1identity_admin.ProvisionAccountRequest.new,
    platformv1identity_admin.ProvisionAccountResponse.new,
  );

  /// ProvisionServiceAccount creates a service_account or workload_identity
  /// with an optional or required expires_at lifetime.
  static const provisionServiceAccount = connect.Spec(
    '/$name/ProvisionServiceAccount',
    connect.StreamType.unary,
    platformv1identity_admin.ProvisionServiceAccountRequest.new,
    platformv1identity_admin.ProvisionServiceAccountResponse.new,
  );

  /// GetAccount retrieves a single account by id within the tenant.
  static const getAccount = connect.Spec(
    '/$name/GetAccount',
    connect.StreamType.unary,
    platformv1identity_admin.GetAccountRequest.new,
    platformv1identity_admin.GetAccountResponse.new,
  );

  /// ListAccounts returns a paginated list of accounts in the tenant.
  static const listAccounts = connect.Spec(
    '/$name/ListAccounts',
    connect.StreamType.unary,
    platformv1identity_admin.ListAccountsRequest.new,
    platformv1identity_admin.ListAccountsResponse.new,
  );

  /// UpdateAccount mutates non-lifecycle attributes (display_name, email,
  /// org_affiliation, clearance). Status transitions go through
  /// Suspend/Recover/Deprovision.
  static const updateAccount = connect.Spec(
    '/$name/UpdateAccount',
    connect.StreamType.unary,
    platformv1identity_admin.UpdateAccountRequest.new,
    platformv1identity_admin.UpdateAccountResponse.new,
  );

  /// AssistedAccountRecovery repoints an account's sign-in email to a new
  /// address and starts a password recovery to it, as ONE operation, for the
  /// case where the holder can no longer reach their REGISTERED mailbox and so
  /// cannot use the anonymous self-service recovery flow.
  /// This is NOT RecoverAccount: that RPC only flips a suspended account back to
  /// "active" (a status change, no credential effect). This one changes the
  /// sign-in email and begins a password recovery.
  /// Deliberately NOT UpdateAccount: UpdateAccount also mutates clearance and
  /// expires_at, so authorizing a broad admin population for it would grant
  /// clearance mutation as a side effect. This RPC cannot touch clearance
  /// because its request does not carry the field.
  /// Authorization and assurance are enforced by the AOID handler + interceptors,
  /// NOT by this contract: a session- or cert-derived admin, a per-procedure
  /// allowlist, an entitlement distinct from any auto-granted 'admin', and — for
  /// session callers — an AAL2+ session. The assurance level is read from the
  /// authenticated session context and is DELIBERATELY NOT a wire field: a
  /// body-carried capability/step-up field would be a spoofable authority
  /// surface, and authority on this service always comes from the session/cert,
  /// never the request body.
  /// Side effects the handler owns: the recovery link goes to new_email; the
  /// PRIOR address (and contact_email, if set) is notified out-of-band so the
  /// legitimate owner witnesses the change. The response is intentionally empty
  /// — no token or recovery URL is ever returned on the wire.
  static const assistedAccountRecovery = connect.Spec(
    '/$name/AssistedAccountRecovery',
    connect.StreamType.unary,
    platformv1identity_admin.AssistedAccountRecoveryRequest.new,
    platformv1identity_admin.AssistedAccountRecoveryResponse.new,
  );

  /// ForcePasswordReset compels the account holder to choose a new password.
  /// The admin never sees, sets, or learns a password. That is not a policy
  /// statement layered on top of this RPC — this service has no set-password
  /// verb at all, and no field on this contract carries a credential in either
  /// direction. The only way any account acquires a password is the holder
  /// redeeming a recovery link themselves.
  /// DISTINCT FROM AssistedAccountRecovery: that RPC exists for the "holder lost
  /// access to their mailbox" case and therefore REPOINTS the address, which
  /// makes it an account-takeover primitive requiring a correspondingly narrow
  /// authorization. This one delivers to the address ALREADY ON FILE and cannot
  /// change it — there is deliberately no email field — so it is the safe verb
  /// for routine support ("reset this user") and does not need repoint-grade
  /// authority.
  /// Side effects the handler owns: a recovery link goes to the address on
  /// file, and ALL of the account's sessions are revoked so a reset actually
  /// ends access rather than merely inviting a change. reason is recorded in
  /// the audit event along with the acting admin.
  /// The response is intentionally empty — no token or recovery URL is ever
  /// returned on the wire.
  static const forcePasswordReset = connect.Spec(
    '/$name/ForcePasswordReset',
    connect.StreamType.unary,
    platformv1identity_admin.ForcePasswordResetRequest.new,
    platformv1identity_admin.ForcePasswordResetResponse.new,
  );

  /// SendAccountActivation mails the account holder the link that lets them set
  /// their FIRST password, for an account that has one provisioned but has never
  /// had a credential.
  /// WHY THIS IS NOT ForcePasswordReset. The mechanism is necessarily identical —
  /// this service has no set-password verb, so a first password is acquired
  /// exactly the way a forgotten one is replaced: the holder redeems an emailed
  /// token. Only the framing differs, and the framing is the entire point.
  /// ForcePasswordReset audits as auth.user.password_reset and sends copy that
  /// opens "your password was reset" and invites the reader to ignore the message
  /// if they did not request it. Sent to somebody who never asked for anything —
  /// a user whose account is being migrated onto this platform — that mail is
  /// indistinguishable from a phishing attempt, and it instructs exactly the
  /// wrong action. The audit record would be a permanent lie besides: nothing was
  /// reset, because there was never a password to reset.
  /// DELIBERATELY DOES NOT REVOKE SESSIONS. ForcePasswordReset revokes because a
  /// reset that leaves an attacker's session alive is not a reset. This RPC has
  /// no such premise: it targets accounts this issuer has never authenticated, so
  /// there is nothing here to revoke, and revoking would be an effect on some
  /// OTHER system's sessions that the caller never asked for.
  /// Like ForcePasswordReset it carries NO email field: the link goes to the
  /// address already on file, so this RPC structurally cannot repoint an account
  /// and is not an account-takeover primitive. An admin who must change the
  /// address first uses AssistedAccountRecovery, which is audited as the
  /// takeover-capable operation it is.
  /// RE-INVOCATION IS SAFE AND ADDITIVE. Each call mints an ADDITIONAL token and
  /// mails an ADDITIONAL link; it invalidates nothing. A link already in flight —
  /// one the holder may be partway through redeeming — keeps working until it
  /// expires or is consumed. This is what makes the RPC safe to drive from a
  /// migration that may be re-run.
  /// Authorization and assurance are enforced by the AOID handler + interceptors,
  /// NOT by this contract, exactly as for every other mutation on this service.
  /// The response is intentionally empty — no token or activation URL is ever
  /// returned on the wire.
  static const sendAccountActivation = connect.Spec(
    '/$name/SendAccountActivation',
    connect.StreamType.unary,
    platformv1identity_admin.SendAccountActivationRequest.new,
    platformv1identity_admin.SendAccountActivationResponse.new,
  );

  /// SuspendAccount transitions the account to "suspended". Attributes retained.
  static const suspendAccount = connect.Spec(
    '/$name/SuspendAccount',
    connect.StreamType.unary,
    platformv1identity_admin.SuspendAccountRequest.new,
    platformv1identity_admin.SuspendAccountResponse.new,
  );

  /// RecoverAccount transitions a suspended account back to "active".
  static const recoverAccount = connect.Spec(
    '/$name/RecoverAccount',
    connect.StreamType.unary,
    platformv1identity_admin.RecoverAccountRequest.new,
    platformv1identity_admin.RecoverAccountResponse.new,
  );

  /// DeprovisionAccount transitions the account to "deleted" (soft delete).
  static const deprovisionAccount = connect.Spec(
    '/$name/DeprovisionAccount',
    connect.StreamType.unary,
    platformv1identity_admin.DeprovisionAccountRequest.new,
    platformv1identity_admin.DeprovisionAccountResponse.new,
  );

  /// DefineGroup creates a tenant-scoped group.
  static const defineGroup = connect.Spec(
    '/$name/DefineGroup',
    connect.StreamType.unary,
    platformv1identity_admin.DefineGroupRequest.new,
    platformv1identity_admin.DefineGroupResponse.new,
  );

  /// ListGroups returns groups in the tenant.
  static const listGroups = connect.Spec(
    '/$name/ListGroups',
    connect.StreamType.unary,
    platformv1identity_admin.ListGroupsRequest.new,
    platformv1identity_admin.ListGroupsResponse.new,
  );

  /// AddAccountToGroup adds an account to a group.
  static const addAccountToGroup = connect.Spec(
    '/$name/AddAccountToGroup',
    connect.StreamType.unary,
    platformv1identity_admin.AddAccountToGroupRequest.new,
    platformv1identity_admin.AddAccountToGroupResponse.new,
  );

  /// RemoveAccountFromGroup removes an account from a group.
  static const removeAccountFromGroup = connect.Spec(
    '/$name/RemoveAccountFromGroup',
    connect.StreamType.unary,
    platformv1identity_admin.RemoveAccountFromGroupRequest.new,
    platformv1identity_admin.RemoveAccountFromGroupResponse.new,
  );

  /// DefineRole creates a tenant-scoped role.
  static const defineRole = connect.Spec(
    '/$name/DefineRole',
    connect.StreamType.unary,
    platformv1identity_admin.DefineRoleRequest.new,
    platformv1identity_admin.DefineRoleResponse.new,
  );

  /// ListRoles returns roles available in the tenant.
  static const listRoles = connect.Spec(
    '/$name/ListRoles',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceListRolesRequest.new,
    platformv1identity_admin.AccountAdminServiceListRolesResponse.new,
  );

  /// AssignRole binds a role to an account.
  static const assignRole = connect.Spec(
    '/$name/AssignRole',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceAssignRoleRequest.new,
    platformv1identity_admin.AccountAdminServiceAssignRoleResponse.new,
  );

  /// RevokeRole unbinds a role from an account.
  static const revokeRole = connect.Spec(
    '/$name/RevokeRole',
    connect.StreamType.unary,
    platformv1identity_admin.RevokeRoleRequest.new,
    platformv1identity_admin.RevokeRoleResponse.new,
  );

  /// SetEntitlement creates or replaces an entitlement on an account.
  static const setEntitlement = connect.Spec(
    '/$name/SetEntitlement',
    connect.StreamType.unary,
    platformv1identity_admin.SetEntitlementRequest.new,
    platformv1identity_admin.SetEntitlementResponse.new,
  );

  /// DeleteEntitlement removes an entitlement from an account.
  static const deleteEntitlement = connect.Spec(
    '/$name/DeleteEntitlement',
    connect.StreamType.unary,
    platformv1identity_admin.DeleteEntitlementRequest.new,
    platformv1identity_admin.DeleteEntitlementResponse.new,
  );

  /// ListEntitlements returns entitlements for an account.
  static const listEntitlements = connect.Spec(
    '/$name/ListEntitlements',
    connect.StreamType.unary,
    platformv1identity_admin.ListEntitlementsRequest.new,
    platformv1identity_admin.ListEntitlementsResponse.new,
  );

  /// CreateTenant creates a new tenant. Super-admin only.
  static const createTenant = connect.Spec(
    '/$name/CreateTenant',
    connect.StreamType.unary,
    platformv1identity_admin.CreateTenantRequest.new,
    platformv1identity_admin.CreateTenantResponse.new,
  );

  /// GetTenant retrieves a tenant by id. Super-admin only.
  static const getTenant = connect.Spec(
    '/$name/GetTenant',
    connect.StreamType.unary,
    platformv1identity_admin.GetTenantRequest.new,
    platformv1identity_admin.GetTenantResponse.new,
  );

  /// ListTenants enumerates all tenants. Super-admin only (AC-2 evidence).
  static const listTenants = connect.Spec(
    '/$name/ListTenants',
    connect.StreamType.unary,
    platformv1identity_admin.ListTenantsRequest.new,
    platformv1identity_admin.ListTenantsResponse.new,
  );

  /// ListPendingRecertifications returns reviews awaiting an admin decision.
  static const listPendingRecertifications = connect.Spec(
    '/$name/ListPendingRecertifications',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceListPendingRecertificationsRequest.new,
    platformv1identity_admin.AccountAdminServiceListPendingRecertificationsResponse.new,
  );

  /// SubmitRecertificationDecision records the calling admin's decision on a
  /// pending review (approved | revoked | deferred). Reviewer is read from
  /// the session context (no field).
  static const submitRecertificationDecision = connect.Spec(
    '/$name/SubmitRecertificationDecision',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceSubmitRecertificationDecisionRequest.new,
    platformv1identity_admin.AccountAdminServiceSubmitRecertificationDecisionResponse.new,
  );

  /// GetRecertificationHistory returns the historical decision log for one
  /// account.
  static const getRecertificationHistory = connect.Spec(
    '/$name/GetRecertificationHistory',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceGetRecertificationHistoryRequest.new,
    platformv1identity_admin.AccountAdminServiceGetRecertificationHistoryResponse.new,
  );

  /// ClearAccountMFAFactors removes all MFA factors for an account (e.g.
  /// lost YubiKey path — LIFE-04 admin assist). reason is required + emitted
  /// as auth.mfa.cleared_by_admin Details.
  static const clearAccountMFAFactors = connect.Spec(
    '/$name/ClearAccountMFAFactors',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceClearAccountMFAFactorsRequest.new,
    platformv1identity_admin.AccountAdminServiceClearAccountMFAFactorsResponse.new,
  );

  /// ListRecoveryEvents returns the password-recovery token history for one
  /// account — the platform-admin "reset activity" view: when recovery was
  /// requested, whether it was consumed or refused, and the originating IP/UA.
  /// Read-only. The token hash is NEVER returned (offline-guess/replay risk).
  /// reason is required + emitted as account.recovery_events.viewed. Subject is
  /// (account_id | email); when email is supplied the handler resolves it to the
  /// account WITHIN tenant_id (email is unique per-tenant only). Authority comes
  /// from the session/cert + interceptors, never the request body.
  static const listRecoveryEvents = connect.Spec(
    '/$name/ListRecoveryEvents',
    connect.StreamType.unary,
    platformv1identity_admin.AccountAdminServiceListRecoveryEventsRequest.new,
    platformv1identity_admin.AccountAdminServiceListRecoveryEventsResponse.new,
  );
}
