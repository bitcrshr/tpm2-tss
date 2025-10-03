const std = @import("std");

pub const ConfigOpts = struct {
    /// Define if building universal (internal helper macro)
    AC_APPLE_UNIVERSAL_BUILD: ?bool = null,

    /// Default FAPI profile used for testing
    DEFAULT_TEST_FAPI_PROFILE: ?[]const u8 = "P_ECC",

    /// Disable Vendor Extensions
    DISABLE_VENDOR: ?bool = null,

    /// DISABLE WEAK CRYPTO ALGORITHMS
    DISABLE_WEAK_CRYPTO: ?bool = null,

    /// "The default TCTIs configuration string"
    ESYS_TCTI_DEFAULT_CONFIG: ?[]const u8 = "",

    /// "The default TCTI library file"
    ESYS_TCTI_DEFAULT_MODULE: ?[]const u8 = "",

    /// Perform integration tests without EK certificate verification
    FAPI_TEST_EK_CERT_LESS: ?bool = true,

    /// If lib curl has curl_url_strerror function
    HAVE_CURL_URL_STRERROR: ?bool = true,

    /// Define to 1 if you have the declaration of `cygwin_conv_path`, and to 0 if
    /// you don't.
    HAVE_DECL_CYGWIN_CONV_PATH: ?bool = null,

    /// Define if you have the GNU dld library.
    HAVE_DLD: ?bool = null,

    /// Define to 1 if you have the `dlerror` function
    HAVE_DLERROR: ?bool = true,

    /// Define to 1 if you have the <dlfcn.h> header file.
    HAVE_DLFCN_H: ?bool = true,

    /// Define if you have the _dyld_func_lookup function.
    HAVE_DYLD: ?bool = null,

    /// Support EVP_sm3 in openssl
    HAVE_EVP_SM3: ?bool = null,

    /// Support EVP_sm4_cfb in openssl
    HAVE_EVP_SM4_CFB: ?bool = null,

    /// Define to 1 if you have the <inttypes.h> header file.
    HAVE_INTTYPES_H: ?bool = true,

    /// Define to 1 if you have the libdl library or equivalent.
    HAVE_LIBDL: ?bool = true,

    /// Define if libdlloader will be built on this platform.
    HAVE_LIBDLLOADER: ?bool = true,

    /// Define to 1 if you have the <minix/config.h> header file.
    HAVE_MINIX_CONFIG_H: ?bool = null,

    /// Define to 1 if you have the `reallocarray' function.
    HAVE_REALLOCARRAY: ?bool = true,

    /// Define to 1 if you have the shl_load function.
    HAVE_SHL_LOAD: ?bool = null,

    /// Define to 1 if you have the <stdint.h> header file.
    HAVE_STDINT_H: ?bool = true,

    /// Define to 1 if you have the <stdio.h> header file.
    HAVE_STDIO_H: ?bool = true,

    /// Define to 1 if you have the <stdlib.h> header file.
    HAVE_STDLIB_H: ?bool = true,

    /// Define to 1 if you have the <strings.h> header file.
    HAVE_STRINGS_H: ?bool = true,

    /// Define to 1 if you have the <string.h> header file.
    HAVE_STRING_H: ?bool = true,

    /// Define to 1 if you have the <sys/stat.h> header file.
    HAVE_SYS_STAT_H: ?bool = null,

    /// Define to 1 if you have the <sys/types.h> header file.
    HAVE_SYS_TYPES_H: ?bool = null,

    /// Define to 1 if you have the <unistd.h> header file.
    HAVE_UNISTD_H: ?bool = null,

    /// Define to 1 if you have the <wchar.h> header file.
    HAVE_WCHAR_H: ?bool = null,

    /// use mssim TCTI for integration tests
    INTEGRATION_TCTI_MSSIM: ?bool = null,

    /// libftdi version 0.x
    LIBFTDI_VERSION: ?[]const u8 = null,

    /// Support for writing to a log file is enabled
    LOG_FILE_ENABLED: ?bool = true,

    /// Define to the sub-directory where libtool stores uninstalled libraries.
    LT_OBJDIR: ?[]const u8 = ".libs/",

    /// "Trace log level"
    MAXLOGLEVEL: ?u8 = 6,

    /// mbedTLS cryptographic backend
    MBED: ?bool = true,

    /// Define if debugging is disabled
    NDEBUG: ?bool = true,

    /// disable use of dlopen
    NO_DL: ?bool = null,

    /// OpenSSL cryptographic backend
    OSSL: ?bool = null,

    /// Name of package
    PACKAGE: ?[]const u8 = "tpm2-tss",

    /// Define to the address where bug reports for this package should be sent.
    PACKAGE_BUGREPORT: ?[]const u8 = "https://github.com/bitcrshr/tpm2-tss-zig/issues",

    /// Define to the full name of this package.
    PACKAGE_NAME: ?[]const u8 = "tpm2-tss",

    /// Define to the full name and version of this package.
    PACKAGE_STRING: ?[]const u8 = "tpm2-tss 4.1.3",

    /// Define to the one symbol short name of this package.
    PACKAGE_TARNAME: ?[]const u8 = "tpm2-tss",

    /// Define to the home page for this package
    PACKAGE_URL: ?[]const u8 = "https://github.com/bitcrshr/tpm2-tss",

    /// Define to the version of this package.
    PACKAGE_VERSION: ?[]const u8 = "4.1.3",

    /// Allow usage of self generated root certificate
    SELF_GENERATED_CERTIFICATE: ?bool = null,

    /// Define to 1 if all of the C90 standard headers exist (not just the ones
    /// required in a freestanding environment). This macro is provided for
    /// backward compatibility; new code need not use it.
    STDC_HEADERS: ?bool = true,

    /// System config dir
    SYSCONFDIR: ?[]const u8 = "/usr/local/etc",

    /// TCTI FOR COMMAND BASED ACCESS TO TPM2 DEVICE
    TCTI_CMD: ?bool = true,

    /// TCTI FOR DEV TPM
    TCTI_DEVICE: ?bool = true,

    /// TCTI FOR FUZZING
    TCTI_FUZZING: ?bool = null,

    /// TCTI FOR USB BASED ACCESS TO I2C BASED TPM OVER THE FTDI MPSSE USB TO I2C
    /// BRIDGE
    TCTI_I2C_FTDI: ?bool = null,

    /// TCTI HELPER FOR I2C BASED ACCESS TO TPM2 DEVICE
    TCTI_I2C_HELPER: ?bool = true,

    /// TCTI FOR MS SIMULATOR
    TCTI_MSSIM: ?bool = true,

    /// TCTI FOR SPIDEV BASED ACCESS TO TPM
    TCTI_SPIDEV: ?bool = true,

    /// TCTI FOR USB BASED ACCESS TO SPI BASED TPM OVER THE FTDI MPSSE USB TO SPI
    TCTI_SPI_FTDI: ?bool = null,

    /// TCTI HELPER FOR SPI BASED ACCESS TO TPM2 DEVICE
    TCTI_SPI_HELPER: ?bool = true,

    /// TCTI FOR USB BASED ACCESS TO LETSTRUST-TPM2GO
    TCTI_SPI_LTT2GO: ?bool = null,

    /// TCTI FOR SWTPM
    TCTI_SWTPM: ?bool = true,

    /// FAPI forced async spinning
    TEST_FAPI_ASYNC: ?bool = null,

    /// Enable for UNIT testing
    UNIT: ?bool = null,

    /// Enable extensions on AIX 3, Interix.
    _ALL_SOURCE: ?bool = null,

    /// Enable general extensions on macOS.
    _DARWIN_C_SOURCE: ?bool = null,

    /// Enable general extensions on Solaris.
    __EXTENSIONS__: ?bool = null,

    /// Enable GNU extensions on systems that have them.
    _GNU_SOURCE: ?bool = true,

    /// Enable X/Open compliant socket functions that do not require linking
    /// with -lxnet on HP-UX 11.11.
    _HPUX_ALT_XOPEN_SOCKET_API: ?bool = null,

    /// Identify the host operating system as Minix.
    /// This macro does not affect the system headers' behavior.
    /// A future release of Autoconf may stop defining this macro.
    _MINIX: ?bool = null,

    /// Enable general extensions on NetBSD.
    /// Enable NetBSD compatibility extensions on Minix.
    _NETBSD_SOURCE: ?bool = null,

    /// Enable OpenBSD compatibility extensions on NetBSD.
    /// Oddly enough, this does nothing on OpenBSD.
    _OPENBSD_SOURCE: ?bool = null,

    /// Define to 1 if needed for POSIX-compatible behavior.
    _POSIX_SOURCE: ?bool = null,

    /// Define to 2 if needed for POSIX-compatible behavior.
    _POSIX_1_SOURCE: ?bool = null,

    /// Enable POSIX-compatible threading on Solaris.
    _POSIX_PTHREAD_SEMANTICS: ?bool = null,

    /// Enable extensions specified by ISO/IEC TS 18661-5:2014.
    __STDC_WANT_IEC_60559_ATTRIBS_EXT__: ?bool = null,

    /// Enable extensions specified by ISO/IEC TS 18661-1:2014.
    __STDC_WANT_IEC_60559_BFP_EXT__: ?bool = null,

    /// Enable extensions specified by ISO/IEC TS 18661-2:2015.
    __STDC_WANT_IEC_60559_DFP_EXT__: ?bool = null,

    /// Enable extensions specified by ISO/IEC TS 18661-4:2015.
    __STDC_WANT_IEC_60559_FUNCS_EXT__: ?bool = null,

    /// Enable extensions specified by ISO/IEC TS 18661-3:2015.
    __STDC_WANT_IEC_60559_TYPES_EXT__: ?bool = null,

    /// Enable extensions specified by ISO/IEC TR 24731-2:2010.
    __STDC_WANT_LIB_EXT2__: ?bool = null,

    /// Enable extensions specified by ISO/IEC 24747:2009.
    __STDC_WANT_MATH_SPEC_FUNCS__: ?bool = null,

    /// Enable extensions on HP NonStop.
    _TANDEM_SOURCE: ?bool = null,

    /// Enable X/Open extensions.  Define to 500 only if necessary
    /// to make mbstate_t available.
    _XOPEN_SOURCE: ?bool = null,

    /// Version number of package
    VERSION: ?[]const u8 = "4.1.3",

    /// Define WORDS_BIGENDIAN to 1 if your processor stores words with the most
    /// significant byte first (like Motorola and SPARC, unlike Intel).
    WORDS_BIGENDIAN: ?bool = null,

    pub fn header(b: *std.Build) *std.Build.Step.ConfigHeader {
        const config_header = b.addConfigHeader(
            std.Build.Step.ConfigHeader.Options{
                .style = .{ .autoconf_undef = b.path("config.h.in") },
                .include_path = "config.h",
            },
            ConfigOpts{},
        );

        return config_header;
    }
};
