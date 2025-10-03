const std = @import("std");
const cfg = @import("./config.zig");

const base_flags = [_][]const u8{"-DHAVE_CONFIG_H"};

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("upstream", .{});

    const config = cfg.ConfigOpts.header(b);

    const lib = b.addLibrary(.{
        .name = "tss2-fapi",
        .root_module = b.addModule("tss2-fapi", .{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    lib.step.dependOn(&config.step);

    lib.root_module.addIncludePath(upstream.path("include/tss2"));
    lib.root_module.addIncludePath(upstream.path("src"));

    lib.root_module.addSystemIncludePath(config.getOutputDir());

    lib.installHeader(config.getOutputFile(), "config.h");

    const openssl = b.dependency("openssl", .{
        .target = target,
        .optimize = optimize,
    });

    const mbedtls = b.dependency("mbedtls", .{
        .target = target,
        .optimize = optimize,
    });

    const jsonc = b.dependency("jsonc", .{
        .target = target,
        .optimize = optimize,
    });

    const libusb_dep = b.dependency("libusb", .{
        .target = target,
        .optimize = optimize,
        .@"system-libudev" = false,
    });

    const tpms = b.dependency("libtpms", .{
        .target = target,
        .optimize = optimize,
    });

    const curl = b.dependency("curl", .{
        .target = target,
        .optimize = optimize,
        .@"use-openssl" = false,
        .@"use-mbedtls" = true,
        .libpsl = false,
        .libssh2 = false,
        .libidn2 = false,
        .nghttp2 = false,
        .@"disable-ldap" = true,
    });

    const libcrypto = openssl.artifact("openssl");
    lib.linkLibrary(libcrypto);

    const libcurl = @import("curl").artifact(curl, .lib);
    lib.linkLibrary(libcurl);

    const libjsonc = jsonc.artifact("json-c");
    lib.linkLibrary(libjsonc);

    const uuid = try libuuid(b, target, optimize);
    lib.linkLibrary(uuid);

    const libmbedtls = mbedtls.artifact("mbedtls");
    lib.linkLibrary(libmbedtls);

    const libusb = libusb_dep.artifact("usb");
    lib.linkLibrary(libusb);
    libusb.installHeader(libusb_dep.path("libusb/libusb.h"), "libusb-1.0/libusb.h");
    lib.addSystemIncludePath(b.path("zig-out/include/libusb-1.0"));

    const libtpms = tpms.artifact("tpms");
    lib.linkLibrary(libtpms);

    fapi(lib, upstream);

    const install = b.addInstallArtifact(lib, .{});
    install.step.dependOn(&lib.step);
    b.install_tls.step.dependOn(&install.step);

    const tst = b.addTest(.{
        .name = "fapi-test",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .root_source_file = b.path("test.zig"),
        }),
    });
    tst.linkLibrary(lib);
    tst.root_module.addIncludePath(lib.getEmittedIncludeTree());

    const run_test = b.addRunArtifact(tst);
    run_test.step.dependOn(&install.step);

    const test_step = b.step("test", "test");
    test_step.dependOn(&run_test.step);
}

fn fapi(
    lib: *std.Build.Step.Compile,
    upstream: *std.Build.Dependency,
) void {
    lib.root_module.addIncludePath(upstream.path("src/tss2-esys"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-fapi"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-mu"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-policy"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-rc"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-sys"));
    lib.root_module.addIncludePath(upstream.path("src/tss2-tcti"));
    lib.root_module.addIncludePath(upstream.path("src/util"));
    lib.root_module.addIncludePath(upstream.path("src/util-io"));

    lib.installHeadersDirectory(upstream.path("include/tss2"), "", .{});

    lib.root_module.addCSourceFiles(.{
        .root = upstream.path("src"),
        .language = .c,
        .flags = &base_flags,
        .files = &.{
            // fapi
            "tss2-fapi/fapi_crypto.c",
            "tss2-fapi/fapi_util.c",
            "tss2-fapi/ifapi_config.c",
            "tss2-fapi/ifapi_curl.c",
            "tss2-fapi/ifapi_eventlog.c",
            "tss2-fapi/ifapi_eventlog_system.c",
            "tss2-fapi/ifapi_get_web_cert.c",
            "tss2-fapi/ifapi_helpers.c",
            "tss2-fapi/ifapi_ima_eventlog.c",
            "tss2-fapi/ifapi_io.c",
            "tss2-fapi/ifapi_json_deserialize.c",
            "tss2-fapi/ifapi_json_eventlog_serialize.c",
            "tss2-fapi/ifapi_json_serialize.c",
            "tss2-fapi/ifapi_keystore.c",
            "tss2-fapi/ifapi_policy.c",
            "tss2-fapi/ifapi_policy_calculate.c",
            "tss2-fapi/ifapi_policy_callbacks.c",
            "tss2-fapi/ifapi_policy_execute.c",
            "tss2-fapi/ifapi_policy_instantiate.c",
            "tss2-fapi/ifapi_policy_json_deserialize.c",
            "tss2-fapi/ifapi_policy_json_serialize.c",
            "tss2-fapi/ifapi_policy_store.c",
            "tss2-fapi/ifapi_policyutil_execute.c",
            "tss2-fapi/ifapi_profiles.c",
            "tss2-fapi/tpm_json_deserialize.c",
            "tss2-fapi/tpm_json_serialize.c",

            // fapi/api
            "tss2-fapi/api/Fapi_AuthorizePolicy.c",
            "tss2-fapi/api/fapi_callback.c",
            "tss2-fapi/api/Fapi_ChangeAuth.c",
            "tss2-fapi/api/Fapi_CreateKey.c",
            "tss2-fapi/api/Fapi_CreateNv.c",
            "tss2-fapi/api/Fapi_CreateSeal.c",
            "tss2-fapi/api/Fapi_Decrypt.c",
            "tss2-fapi/api/Fapi_Delete.c",
            "tss2-fapi/api/Fapi_Encrypt.c",
            "tss2-fapi/api/Fapi_ExportKey.c",
            "tss2-fapi/api/Fapi_ExportPolicy.c",
            "tss2-fapi/api/Fapi_Finalize.c",
            "tss2-fapi/api/Fapi_Free.c",
            "tss2-fapi/api/Fapi_GetAppData.c",
            "tss2-fapi/api/Fapi_GetCertificate.c",
            "tss2-fapi/api/Fapi_GetDescription.c",
            "tss2-fapi/api/Fapi_GetEsysBlob.c",
            "tss2-fapi/api/Fapi_GetInfo.c",
            "tss2-fapi/api/Fapi_GetPlatformCertificates.c",
            "tss2-fapi/api/Fapi_GetPollHandles.c",
            "tss2-fapi/api/Fapi_GetRandom.c",
            "tss2-fapi/api/Fapi_GetTcti.c",
            "tss2-fapi/api/Fapi_GetTpmBlobs.c",
            "tss2-fapi/api/Fapi_Import.c",
            "tss2-fapi/api/Fapi_Initialize.c",
            "tss2-fapi/api/Fapi_List.c",
            "tss2-fapi/api/Fapi_NvExtend.c",
            "tss2-fapi/api/Fapi_NvIncrement.c",
            "tss2-fapi/api/Fapi_NvRead.c",
            "tss2-fapi/api/Fapi_NvSetBits.c",
            "tss2-fapi/api/Fapi_NvWrite.c",
            "tss2-fapi/api/Fapi_PcrExtend.c",
            "tss2-fapi/api/Fapi_PcrRead.c",
            "tss2-fapi/api/Fapi_Provision.c",
            "tss2-fapi/api/Fapi_Quote.c",
            "tss2-fapi/api/Fapi_SetAppData.c",
            "tss2-fapi/api/Fapi_SetCertificate.c",
            "tss2-fapi/api/Fapi_SetDescription.c",
            "tss2-fapi/api/Fapi_Sign.c",
            "tss2-fapi/api/Fapi_Unseal.c",
            "tss2-fapi/api/Fapi_VerifyQuote.c",
            "tss2-fapi/api/Fapi_VerifySignature.c",
            "tss2-fapi/api/Fapi_WriteAuthorizeNV.c",

            // esys
            "tss2-esys/esys_context.c",
            "tss2-esys/esys_crypto.c",
            "tss2-esys/esys_crypto_mbed.c",
            // "tss2-esys/esys_crypto_ossl.c",
            "tss2-esys/esys_free.c",
            "tss2-esys/esys_iutil.c",
            "tss2-esys/esys_mu.c",
            "tss2-esys/esys_tr.c",

            // esys/api
            "tss2-esys/api/Esys_AC_GetCapability.c",
            "tss2-esys/api/Esys_AC_Send.c",
            "tss2-esys/api/Esys_ActivateCredential.c",
            "tss2-esys/api/Esys_ACT_SetTimeout.c",
            "tss2-esys/api/Esys_Certify.c",
            "tss2-esys/api/Esys_CertifyCreation.c",
            "tss2-esys/api/Esys_CertifyX509.c",
            "tss2-esys/api/Esys_ChangeEPS.c",
            "tss2-esys/api/Esys_ChangePPS.c",
            "tss2-esys/api/Esys_Clear.c",
            "tss2-esys/api/Esys_ClearControl.c",
            "tss2-esys/api/Esys_ClockRateAdjust.c",
            "tss2-esys/api/Esys_ClockSet.c",
            "tss2-esys/api/Esys_Commit.c",
            "tss2-esys/api/Esys_ContextLoad.c",
            "tss2-esys/api/Esys_ContextSave.c",
            "tss2-esys/api/Esys_Create.c",
            "tss2-esys/api/Esys_CreateLoaded.c",
            "tss2-esys/api/Esys_CreatePrimary.c",
            "tss2-esys/api/Esys_DictionaryAttackLockReset.c",
            "tss2-esys/api/Esys_DictionaryAttackParameters.c",
            "tss2-esys/api/Esys_Duplicate.c",
            "tss2-esys/api/Esys_ECC_Parameters.c",
            "tss2-esys/api/Esys_ECDH_KeyGen.c",
            "tss2-esys/api/Esys_ECDH_ZGen.c",
            "tss2-esys/api/Esys_EC_Ephemeral.c",
            "tss2-esys/api/Esys_EncryptDecrypt2.c",
            "tss2-esys/api/Esys_EncryptDecrypt.c",
            "tss2-esys/api/Esys_EventSequenceComplete.c",
            "tss2-esys/api/Esys_EvictControl.c",
            "tss2-esys/api/Esys_FieldUpgradeData.c",
            "tss2-esys/api/Esys_FieldUpgradeStart.c",
            "tss2-esys/api/Esys_FirmwareRead.c",
            "tss2-esys/api/Esys_FlushContext.c",
            "tss2-esys/api/Esys_GetCapability.c",
            "tss2-esys/api/Esys_GetCommandAuditDigest.c",
            "tss2-esys/api/Esys_GetRandom.c",
            "tss2-esys/api/Esys_GetSessionAuditDigest.c",
            "tss2-esys/api/Esys_GetTestResult.c",
            "tss2-esys/api/Esys_GetTime.c",
            "tss2-esys/api/Esys_Hash.c",
            "tss2-esys/api/Esys_HashSequenceStart.c",
            "tss2-esys/api/Esys_HierarchyChangeAuth.c",
            "tss2-esys/api/Esys_HierarchyControl.c",
            "tss2-esys/api/Esys_HMAC.c",
            "tss2-esys/api/Esys_HMAC_Start.c",
            "tss2-esys/api/Esys_Import.c",
            "tss2-esys/api/Esys_IncrementalSelfTest.c",
            "tss2-esys/api/Esys_Load.c",
            "tss2-esys/api/Esys_LoadExternal.c",
            "tss2-esys/api/Esys_MAC.c",
            "tss2-esys/api/Esys_MAC_Start.c",
            "tss2-esys/api/Esys_MakeCredential.c",
            "tss2-esys/api/Esys_NV_Certify.c",
            "tss2-esys/api/Esys_NV_ChangeAuth.c",
            "tss2-esys/api/Esys_NV_DefineSpace.c",
            "tss2-esys/api/Esys_NV_Extend.c",
            "tss2-esys/api/Esys_NV_GlobalWriteLock.c",
            "tss2-esys/api/Esys_NV_Increment.c",
            "tss2-esys/api/Esys_NV_Read.c",
            "tss2-esys/api/Esys_NV_ReadLock.c",
            "tss2-esys/api/Esys_NV_ReadPublic.c",
            "tss2-esys/api/Esys_NV_SetBits.c",
            "tss2-esys/api/Esys_NV_UndefineSpace.c",
            "tss2-esys/api/Esys_NV_UndefineSpaceSpecial.c",
            "tss2-esys/api/Esys_NV_Write.c",
            "tss2-esys/api/Esys_NV_WriteLock.c",
            "tss2-esys/api/Esys_ObjectChangeAuth.c",
            "tss2-esys/api/Esys_PCR_Allocate.c",
            "tss2-esys/api/Esys_PCR_Event.c",
            "tss2-esys/api/Esys_PCR_Extend.c",
            "tss2-esys/api/Esys_PCR_Read.c",
            "tss2-esys/api/Esys_PCR_Reset.c",
            "tss2-esys/api/Esys_PCR_SetAuthPolicy.c",
            "tss2-esys/api/Esys_PCR_SetAuthValue.c",
            "tss2-esys/api/Esys_Policy_AC_SendSelect.c",
            "tss2-esys/api/Esys_PolicyAuthorize.c",
            "tss2-esys/api/Esys_PolicyAuthorizeNV.c",
            "tss2-esys/api/Esys_PolicyAuthValue.c",
            "tss2-esys/api/Esys_PolicyCommandCode.c",
            "tss2-esys/api/Esys_PolicyCounterTimer.c",
            "tss2-esys/api/Esys_PolicyCpHash.c",
            "tss2-esys/api/Esys_PolicyDuplicationSelect.c",
            "tss2-esys/api/Esys_PolicyGetDigest.c",
            "tss2-esys/api/Esys_PolicyLocality.c",
            "tss2-esys/api/Esys_PolicyNameHash.c",
            "tss2-esys/api/Esys_PolicyNV.c",
            "tss2-esys/api/Esys_PolicyNvWritten.c",
            "tss2-esys/api/Esys_PolicyOR.c",
            "tss2-esys/api/Esys_PolicyPassword.c",
            "tss2-esys/api/Esys_PolicyPCR.c",
            "tss2-esys/api/Esys_PolicyPhysicalPresence.c",
            "tss2-esys/api/Esys_PolicyRestart.c",
            "tss2-esys/api/Esys_PolicySecret.c",
            "tss2-esys/api/Esys_PolicySigned.c",
            "tss2-esys/api/Esys_PolicyTemplate.c",
            "tss2-esys/api/Esys_PolicyTicket.c",
            "tss2-esys/api/Esys_PP_Commands.c",
            "tss2-esys/api/Esys_Quote.c",
            "tss2-esys/api/Esys_ReadClock.c",
            "tss2-esys/api/Esys_ReadPublic.c",
            "tss2-esys/api/Esys_Rewrap.c",
            "tss2-esys/api/Esys_RSA_Decrypt.c",
            "tss2-esys/api/Esys_RSA_Encrypt.c",
            "tss2-esys/api/Esys_SelfTest.c",
            "tss2-esys/api/Esys_SequenceComplete.c",
            "tss2-esys/api/Esys_SequenceUpdate.c",
            "tss2-esys/api/Esys_SetAlgorithmSet.c",
            "tss2-esys/api/Esys_SetCommandCodeAuditStatus.c",
            "tss2-esys/api/Esys_SetPrimaryPolicy.c",
            "tss2-esys/api/Esys_Shutdown.c",
            "tss2-esys/api/Esys_Sign.c",
            "tss2-esys/api/Esys_StartAuthSession.c",
            "tss2-esys/api/Esys_Startup.c",
            "tss2-esys/api/Esys_StirRandom.c",
            "tss2-esys/api/Esys_TestParms.c",
            "tss2-esys/api/Esys_Unseal.c",
            "tss2-esys/api/Esys_Vendor_TCG_Test.c",
            "tss2-esys/api/Esys_VerifySignature.c",
            "tss2-esys/api/Esys_ZGen_2Phase.c",

            // sys
            "tss2-sys/sysapi_util.c",

            // mu
            "tss2-mu/base-types.c",
            "tss2-mu/tpm2b-types.c",
            "tss2-mu/tpma-types.c",
            "tss2-mu/tpml-types.c",
            "tss2-mu/tpms-types.c",
            "tss2-mu/tpmt-types.c",
            "tss2-mu/tpmu-types.c",

            // tcti
            "tss2-tcti/tcti-cmd.c",
            "tss2-tcti/tcti-common.c",
            "tss2-tcti/tcti-device.c",
            // "tss2-tcti/tcti-i2c-ftdi.c",
            "tss2-tcti/tcti-i2c-helper.c",
            "tss2-tcti/tctildr.c",
            "tss2-tcti/tctildr-dl.c",
            "tss2-tcti/tctildr-nodl.c",
            "tss2-tcti/tcti-libtpms.c",
            "tss2-tcti/tcti-mssim.c",
            "tss2-tcti/tcti-pcap-builder.c",
            "tss2-tcti/tcti-pcap.c",
            "tss2-tcti/tcti-spidev.c",
            // "tss2-tcti/tcti-spi-ftdi.c",
            "tss2-tcti/tcti-spi-helper.c",
            "tss2-tcti/tcti-spi-ltt2go.c",
            "tss2-tcti/tcti-swtpm.c",
            // "tss2-tcti/tcti-tbs.c",

            // tcti/mpsse
            // "tss2-tcti/mpsse/mpsse.c",
            // "tss2-tcti/mpsse/support.c",

            // sys
            "tss2-sys/sysapi_util.c",

            // sys/api
            "tss2-sys/api/Tss2_Sys_AC_GetCapability.c",
            "tss2-sys/api/Tss2_Sys_AC_Send.c",
            "tss2-sys/api/Tss2_Sys_ActivateCredential.c",
            "tss2-sys/api/Tss2_Sys_ACT_SetTimeout.c",
            "tss2-sys/api/Tss2_Sys_Certify.c",
            "tss2-sys/api/Tss2_Sys_CertifyCreation.c",
            "tss2-sys/api/Tss2_Sys_CertifyX509.c",
            "tss2-sys/api/Tss2_Sys_ChangeEPS.c",
            "tss2-sys/api/Tss2_Sys_ChangePPS.c",
            "tss2-sys/api/Tss2_Sys_Clear.c",
            "tss2-sys/api/Tss2_Sys_ClearControl.c",
            "tss2-sys/api/Tss2_Sys_ClockRateAdjust.c",
            "tss2-sys/api/Tss2_Sys_ClockSet.c",
            "tss2-sys/api/Tss2_Sys_Commit.c",
            "tss2-sys/api/Tss2_Sys_ContextLoad.c",
            "tss2-sys/api/Tss2_Sys_ContextSave.c",
            "tss2-sys/api/Tss2_Sys_Create.c",
            "tss2-sys/api/Tss2_Sys_CreateLoaded.c",
            "tss2-sys/api/Tss2_Sys_CreatePrimary.c",
            "tss2-sys/api/Tss2_Sys_DictionaryAttackLockReset.c",
            "tss2-sys/api/Tss2_Sys_DictionaryAttackParameters.c",
            "tss2-sys/api/Tss2_Sys_Duplicate.c",
            "tss2-sys/api/Tss2_Sys_ECC_Parameters.c",
            "tss2-sys/api/Tss2_Sys_ECDH_KeyGen.c",
            "tss2-sys/api/Tss2_Sys_ECDH_ZGen.c",
            "tss2-sys/api/Tss2_Sys_EC_Ephemeral.c",
            "tss2-sys/api/Tss2_Sys_EncryptDecrypt2.c",
            "tss2-sys/api/Tss2_Sys_EncryptDecrypt.c",
            "tss2-sys/api/Tss2_Sys_EventSequenceComplete.c",
            "tss2-sys/api/Tss2_Sys_EvictControl.c",
            "tss2-sys/api/Tss2_Sys_Execute.c",
            "tss2-sys/api/Tss2_Sys_FieldUpgradeData.c",
            "tss2-sys/api/Tss2_Sys_FieldUpgradeStart.c",
            "tss2-sys/api/Tss2_Sys_Finalize.c",
            "tss2-sys/api/Tss2_Sys_FirmwareRead.c",
            "tss2-sys/api/Tss2_Sys_FlushContext.c",
            "tss2-sys/api/Tss2_Sys_GetCapability.c",
            "tss2-sys/api/Tss2_Sys_GetCommandAuditDigest.c",
            "tss2-sys/api/Tss2_Sys_GetCommandCode.c",
            "tss2-sys/api/Tss2_Sys_GetContextSize.c",
            "tss2-sys/api/Tss2_Sys_GetCpBuffer.c",
            "tss2-sys/api/Tss2_Sys_GetDecryptParam.c",
            "tss2-sys/api/Tss2_Sys_GetEncryptParam.c",
            "tss2-sys/api/Tss2_Sys_GetRandom.c",
            "tss2-sys/api/Tss2_Sys_GetRpBuffer.c",
            "tss2-sys/api/Tss2_Sys_GetRspAuths.c",
            "tss2-sys/api/Tss2_Sys_GetSessionAuditDigest.c",
            "tss2-sys/api/Tss2_Sys_GetTctiContext.c",
            "tss2-sys/api/Tss2_Sys_GetTestResult.c",
            "tss2-sys/api/Tss2_Sys_GetTime.c",
            "tss2-sys/api/Tss2_Sys_Hash.c",
            "tss2-sys/api/Tss2_Sys_HashSequenceStart.c",
            "tss2-sys/api/Tss2_Sys_HierarchyChangeAuth.c",
            "tss2-sys/api/Tss2_Sys_HierarchyControl.c",
            "tss2-sys/api/Tss2_Sys_HMAC.c",
            "tss2-sys/api/Tss2_Sys_HMAC_Start.c",
            "tss2-sys/api/Tss2_Sys_Import.c",
            "tss2-sys/api/Tss2_Sys_IncrementalSelfTest.c",
            "tss2-sys/api/Tss2_Sys_Initialize.c",
            "tss2-sys/api/Tss2_Sys_Load.c",
            "tss2-sys/api/Tss2_Sys_LoadExternal.c",
            "tss2-sys/api/Tss2_Sys_MAC.c",
            "tss2-sys/api/Tss2_Sys_MAC_Start.c",
            "tss2-sys/api/Tss2_Sys_MakeCredential.c",
            "tss2-sys/api/Tss2_Sys_NV_Certify.c",
            "tss2-sys/api/Tss2_Sys_NV_ChangeAuth.c",
            "tss2-sys/api/Tss2_Sys_NV_DefineSpace.c",
            "tss2-sys/api/Tss2_Sys_NV_Extend.c",
            "tss2-sys/api/Tss2_Sys_NV_GlobalWriteLock.c",
            "tss2-sys/api/Tss2_Sys_NV_Increment.c",
            "tss2-sys/api/Tss2_Sys_NV_Read.c",
            "tss2-sys/api/Tss2_Sys_NV_ReadLock.c",
            "tss2-sys/api/Tss2_Sys_NV_ReadPublic.c",
            "tss2-sys/api/Tss2_Sys_NV_SetBits.c",
            "tss2-sys/api/Tss2_Sys_NV_UndefineSpace.c",
            "tss2-sys/api/Tss2_Sys_NV_UndefineSpaceSpecial.c",
            "tss2-sys/api/Tss2_Sys_NV_Write.c",
            "tss2-sys/api/Tss2_Sys_NV_WriteLock.c",
            "tss2-sys/api/Tss2_Sys_ObjectChangeAuth.c",
            "tss2-sys/api/Tss2_Sys_PCR_Allocate.c",
            "tss2-sys/api/Tss2_Sys_PCR_Event.c",
            "tss2-sys/api/Tss2_Sys_PCR_Extend.c",
            "tss2-sys/api/Tss2_Sys_PCR_Read.c",
            "tss2-sys/api/Tss2_Sys_PCR_Reset.c",
            "tss2-sys/api/Tss2_Sys_PCR_SetAuthPolicy.c",
            "tss2-sys/api/Tss2_Sys_PCR_SetAuthValue.c",
            "tss2-sys/api/Tss2_Sys_Policy_AC_SendSelect.c",
            "tss2-sys/api/Tss2_Sys_PolicyAuthorize.c",
            "tss2-sys/api/Tss2_Sys_PolicyAuthorizeNV.c",
            "tss2-sys/api/Tss2_Sys_PolicyAuthValue.c",
            "tss2-sys/api/Tss2_Sys_PolicyCommandCode.c",
            "tss2-sys/api/Tss2_Sys_PolicyCounterTimer.c",
            "tss2-sys/api/Tss2_Sys_PolicyCpHash.c",
            "tss2-sys/api/Tss2_Sys_PolicyDuplicationSelect.c",
            "tss2-sys/api/Tss2_Sys_PolicyGetDigest.c",
            "tss2-sys/api/Tss2_Sys_PolicyLocality.c",
            "tss2-sys/api/Tss2_Sys_PolicyNameHash.c",
            "tss2-sys/api/Tss2_Sys_PolicyNV.c",
            "tss2-sys/api/Tss2_Sys_PolicyNvWritten.c",
            "tss2-sys/api/Tss2_Sys_PolicyOR.c",
            "tss2-sys/api/Tss2_Sys_PolicyPassword.c",
            "tss2-sys/api/Tss2_Sys_PolicyPCR.c",
            "tss2-sys/api/Tss2_Sys_PolicyPhysicalPresence.c",
            "tss2-sys/api/Tss2_Sys_PolicyRestart.c",
            "tss2-sys/api/Tss2_Sys_PolicySecret.c",
            "tss2-sys/api/Tss2_Sys_PolicySigned.c",
            "tss2-sys/api/Tss2_Sys_PolicyTemplate.c",
            "tss2-sys/api/Tss2_Sys_PolicyTicket.c",
            "tss2-sys/api/Tss2_Sys_PP_Commands.c",
            "tss2-sys/api/Tss2_Sys_Quote.c",
            "tss2-sys/api/Tss2_Sys_ReadClock.c",
            "tss2-sys/api/Tss2_Sys_ReadPublic.c",
            "tss2-sys/api/Tss2_Sys_Rewrap.c",
            "tss2-sys/api/Tss2_Sys_RSA_Decrypt.c",
            "tss2-sys/api/Tss2_Sys_RSA_Encrypt.c",
            "tss2-sys/api/Tss2_Sys_SelfTest.c",
            "tss2-sys/api/Tss2_Sys_SequenceComplete.c",
            "tss2-sys/api/Tss2_Sys_SequenceUpdate.c",
            "tss2-sys/api/Tss2_Sys_SetAlgorithmSet.c",
            "tss2-sys/api/Tss2_Sys_SetCmdAuths.c",
            "tss2-sys/api/Tss2_Sys_SetCommandCodeAuditStatus.c",
            "tss2-sys/api/Tss2_Sys_SetDecryptParam.c",
            "tss2-sys/api/Tss2_Sys_SetEncryptParam.c",
            "tss2-sys/api/Tss2_Sys_SetPrimaryPolicy.c",
            "tss2-sys/api/Tss2_Sys_Shutdown.c",
            "tss2-sys/api/Tss2_Sys_Sign.c",
            "tss2-sys/api/Tss2_Sys_StartAuthSession.c",
            "tss2-sys/api/Tss2_Sys_Startup.c",
            "tss2-sys/api/Tss2_Sys_StirRandom.c",
            "tss2-sys/api/Tss2_Sys_TestParms.c",
            "tss2-sys/api/Tss2_Sys_Unseal.c",
            "tss2-sys/api/Tss2_Sys_Vendor_TCG_Test.c",
            "tss2-sys/api/Tss2_Sys_VerifySignature.c",
            "tss2-sys/api/Tss2_Sys_ZGen_2Phase.c",

            // util
            "util/key-value-parse.c",
            "util/log.c",

            // util-io
            "util-io/io.c",

            // rc
            "tss2-rc/tss2_rc.c",

            // policy
            "tss2-policy/tss2_policy.c",
        },
    });
}

fn libuuid(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) !*std.Build.Step.Compile {
    const util_linux = b.dependency("util-linux", .{});

    const lib = b.addLibrary(.{
        .name = "uuid",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    lib.addCSourceFiles(.{
        .root = util_linux.path("libuuid/src"),
        .language = .c,
        .files = &.{
            "clear.c",
            "compare.c",
            "copy.c",
            "gen_uuid.c",
            "isnull.c",
            "pack.c",
            "parse.c",
            "predefined.c",
            "test_uuid.c",
            "unpack.c",
            "unparse.c",
            "uuid_time.c",
        },
        .flags = &.{
            "-DHAVE_ERR_H",
            "-DHAVE_UNISTD_H",
            "-DHAVE_STDLIB_H",
            "-DHAVE_SYS_TIME_H",
            "-DHAVE_SYS_FILE_H",
            "-DHAVE_SYS_IOCTL_H",
            "-DHAVE_SYS_SOCKET_H",
            "-DHAVE_SYS_UN_H",
            // "-DHAVE_SYS_SOCKIO_H",
            "-DHAVE_NET_IF_H",
            "-DHAVE_NETINET_IN_H",
            // "-DHAVE_NET_IF_DL_H",
            "-DHAVE_SYS_SYSCALL_H",
            "-DHAVE_LIBPTHREAD",
            "-DHAVE_NANOSLEEP",
            "-DHAVE_REALLOCARRAY",
            "-D_PATH_LOCALSTATEDIR=\"/var\"",
        },
    });

    lib.installHeader(util_linux.path("libuuid/src/uuid.h"), "uuid/uuid.h");
    lib.addIncludePath(util_linux.path("libuuid/src"));
    lib.addIncludePath(util_linux.path("include"));

    return lib;
}
