//
//  Generated code. Do not modify.
//  source: platform/v1/identity_admin.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity_admin.pb.dart" as platformv1identity_admin;
import "identity_admin.connect.spec.dart" as specs;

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
extension type AccountAdminServiceClient (connect.Transport _transport) {
  /// ProvisionAccount creates a human user account.
  Future<platformv1identity_admin.ProvisionAccountResponse> provisionAccount(
    platformv1identity_admin.ProvisionAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.provisionAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ProvisionServiceAccount creates a service_account or workload_identity
  /// with an optional or required expires_at lifetime.
  Future<platformv1identity_admin.ProvisionServiceAccountResponse> provisionServiceAccount(
    platformv1identity_admin.ProvisionServiceAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.provisionServiceAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetAccount retrieves a single account by id within the tenant.
  Future<platformv1identity_admin.GetAccountResponse> getAccount(
    platformv1identity_admin.GetAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.getAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListAccounts returns a paginated list of accounts in the tenant.
  Future<platformv1identity_admin.ListAccountsResponse> listAccounts(
    platformv1identity_admin.ListAccountsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listAccounts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateAccount mutates non-lifecycle attributes (display_name, email,
  /// org_affiliation, clearance). Status transitions go through
  /// Suspend/Recover/Deprovision.
  Future<platformv1identity_admin.UpdateAccountResponse> updateAccount(
    platformv1identity_admin.UpdateAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.updateAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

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
  Future<platformv1identity_admin.AssistedAccountRecoveryResponse> assistedAccountRecovery(
    platformv1identity_admin.AssistedAccountRecoveryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.assistedAccountRecovery,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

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
  Future<platformv1identity_admin.ForcePasswordResetResponse> forcePasswordReset(
    platformv1identity_admin.ForcePasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.forcePasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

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
  Future<platformv1identity_admin.SendAccountActivationResponse> sendAccountActivation(
    platformv1identity_admin.SendAccountActivationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.sendAccountActivation,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SuspendAccount transitions the account to "suspended". Attributes retained.
  Future<platformv1identity_admin.SuspendAccountResponse> suspendAccount(
    platformv1identity_admin.SuspendAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.suspendAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecoverAccount transitions a suspended account back to "active".
  Future<platformv1identity_admin.RecoverAccountResponse> recoverAccount(
    platformv1identity_admin.RecoverAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.recoverAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeprovisionAccount transitions the account to "deleted" (soft delete).
  Future<platformv1identity_admin.DeprovisionAccountResponse> deprovisionAccount(
    platformv1identity_admin.DeprovisionAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.deprovisionAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DefineGroup creates a tenant-scoped group.
  Future<platformv1identity_admin.DefineGroupResponse> defineGroup(
    platformv1identity_admin.DefineGroupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.defineGroup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListGroups returns groups in the tenant.
  Future<platformv1identity_admin.ListGroupsResponse> listGroups(
    platformv1identity_admin.ListGroupsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listGroups,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AddAccountToGroup adds an account to a group.
  Future<platformv1identity_admin.AddAccountToGroupResponse> addAccountToGroup(
    platformv1identity_admin.AddAccountToGroupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.addAccountToGroup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RemoveAccountFromGroup removes an account from a group.
  Future<platformv1identity_admin.RemoveAccountFromGroupResponse> removeAccountFromGroup(
    platformv1identity_admin.RemoveAccountFromGroupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.removeAccountFromGroup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DefineRole creates a tenant-scoped role.
  Future<platformv1identity_admin.DefineRoleResponse> defineRole(
    platformv1identity_admin.DefineRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.defineRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListRoles returns roles available in the tenant.
  Future<platformv1identity_admin.AccountAdminServiceListRolesResponse> listRoles(
    platformv1identity_admin.AccountAdminServiceListRolesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listRoles,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AssignRole binds a role to an account.
  Future<platformv1identity_admin.AccountAdminServiceAssignRoleResponse> assignRole(
    platformv1identity_admin.AccountAdminServiceAssignRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.assignRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RevokeRole unbinds a role from an account.
  Future<platformv1identity_admin.RevokeRoleResponse> revokeRole(
    platformv1identity_admin.RevokeRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.revokeRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetEntitlement creates or replaces an entitlement on an account.
  Future<platformv1identity_admin.SetEntitlementResponse> setEntitlement(
    platformv1identity_admin.SetEntitlementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.setEntitlement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteEntitlement removes an entitlement from an account.
  Future<platformv1identity_admin.DeleteEntitlementResponse> deleteEntitlement(
    platformv1identity_admin.DeleteEntitlementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.deleteEntitlement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListEntitlements returns entitlements for an account.
  Future<platformv1identity_admin.ListEntitlementsResponse> listEntitlements(
    platformv1identity_admin.ListEntitlementsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listEntitlements,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateTenant creates a new tenant. Super-admin only.
  Future<platformv1identity_admin.CreateTenantResponse> createTenant(
    platformv1identity_admin.CreateTenantRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.createTenant,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetTenant retrieves a tenant by id. Super-admin only.
  Future<platformv1identity_admin.GetTenantResponse> getTenant(
    platformv1identity_admin.GetTenantRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.getTenant,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListTenants enumerates all tenants. Super-admin only (AC-2 evidence).
  Future<platformv1identity_admin.ListTenantsResponse> listTenants(
    platformv1identity_admin.ListTenantsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listTenants,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListPendingRecertifications returns reviews awaiting an admin decision.
  Future<platformv1identity_admin.AccountAdminServiceListPendingRecertificationsResponse> listPendingRecertifications(
    platformv1identity_admin.AccountAdminServiceListPendingRecertificationsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listPendingRecertifications,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SubmitRecertificationDecision records the calling admin's decision on a
  /// pending review (approved | revoked | deferred). Reviewer is read from
  /// the session context (no field).
  Future<platformv1identity_admin.AccountAdminServiceSubmitRecertificationDecisionResponse> submitRecertificationDecision(
    platformv1identity_admin.AccountAdminServiceSubmitRecertificationDecisionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.submitRecertificationDecision,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetRecertificationHistory returns the historical decision log for one
  /// account.
  Future<platformv1identity_admin.AccountAdminServiceGetRecertificationHistoryResponse> getRecertificationHistory(
    platformv1identity_admin.AccountAdminServiceGetRecertificationHistoryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.getRecertificationHistory,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ClearAccountMFAFactors removes all MFA factors for an account (e.g.
  /// lost YubiKey path — LIFE-04 admin assist). reason is required + emitted
  /// as auth.mfa.cleared_by_admin Details.
  Future<platformv1identity_admin.AccountAdminServiceClearAccountMFAFactorsResponse> clearAccountMFAFactors(
    platformv1identity_admin.AccountAdminServiceClearAccountMFAFactorsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.clearAccountMFAFactors,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListRecoveryEvents returns the password-recovery token history for one
  /// account — the platform-admin "reset activity" view: when recovery was
  /// requested, whether it was consumed or refused, and the originating IP/UA.
  /// Read-only. The token hash is NEVER returned (offline-guess/replay risk).
  /// reason is required + emitted as account.recovery_events.viewed. Subject is
  /// (account_id | email); when email is supplied the handler resolves it to the
  /// account WITHIN tenant_id (email is unique per-tenant only). Authority comes
  /// from the session/cert + interceptors, never the request body.
  Future<platformv1identity_admin.AccountAdminServiceListRecoveryEventsResponse> listRecoveryEvents(
    platformv1identity_admin.AccountAdminServiceListRecoveryEventsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AccountAdminService.listRecoveryEvents,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
