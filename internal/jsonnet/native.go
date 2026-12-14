package jsonnet

import (
	"fmt"
	"net/netip"

	"github.com/google/go-jsonnet"
	"github.com/google/go-jsonnet/ast"

	bcrypt_lib "github.com/vshn/espejote/internal/bcrypt"
)

// ConfigureNativeFunctions registers the native functions exposed in
// `espejote-native.libsonnet` in the passed Jsonnet VM.
func ConfigureNativeFunctions(jvm *jsonnet.VM) {
	jvm.NativeFunction(&jsonnet.NativeFunction{
		Name:   "bcrypt",
		Func:   WrapJsonnetFunctionErrorToTuple(jsonnetBcrypt),
		Params: ast.Identifiers{"password", "salt"},
	})
	jvm.NativeFunction(&jsonnet.NativeFunction{
		Name:   "ipVersion",
		Func:   WrapJsonnetFunctionErrorToTuple(ipVersion),
		Params: ast.Identifiers{"ip"},
	})
	jvm.NativeFunction(&jsonnet.NativeFunction{
		Name:   "isPrivateIP",
		Func:   WrapJsonnetFunctionErrorToTuple(isPrivateIP),
		Params: ast.Identifiers{"ip"},
	})
	jvm.NativeFunction(&jsonnet.NativeFunction{
		Name:   "inCIDR",
		Func:   WrapJsonnetFunctionErrorToTuple(inCIDR),
		Params: ast.Identifiers{"ip", "cidr"},
	})
}

func jsonnetBcrypt(args []any) (any, error) {
	password, salt, err := twoStringArguments(args)
	if err != nil {
		return nil, err
	}
	hash, err := bcrypt_lib.GenerateFromPasswordWithSalt([]byte(password), []byte(salt), bcrypt_lib.DefaultCost)
	if err != nil {
		return nil, err
	}
	return string(hash), nil
}

func ipVersion(args []any) (float64, error) {
	ip, err := oneStringArgument(args)
	if err != nil {
		return 0, err
	}
	parsedIP, err := netip.ParseAddr(ip)
	if err != nil {
		return 0, err
	}
	if parsedIP.Is4() {
		return 4, nil
	}
	return 6, nil
}

func isPrivateIP(args []any) (bool, error) {
	ip, err := oneStringArgument(args)
	if err != nil {
		return false, err
	}
	parsedIP, err := netip.ParseAddr(ip)
	if err != nil {
		return false, err
	}
	return parsedIP.IsPrivate(), nil
}

func inCIDR(args []any) (bool, error) {
	ip, cidr, err := twoStringArguments(args)
	if err != nil {
		return false, err
	}
	parsedIP, err := netip.ParseAddr(ip)
	if err != nil {
		return false, err
	}
	parsedCIDR, err := netip.ParsePrefix(cidr)
	if err != nil {
		return false, err
	}
	return parsedCIDR.Contains(parsedIP), nil
}

func oneStringArgument(args []any) (string, error) {
	if len(args) != 1 {
		return "", fmt.Errorf("Expected one argument")
	}
	if value, ok := args[0].(string); ok {
		return value, nil
	}
	return "", fmt.Errorf("Expected argument to be string")
}

func twoStringArguments(args []any) (string, string, error) {
	if len(args) != 2 {
		return "", "", fmt.Errorf("Expected two arguments")
	}
	var arg1, arg2 string
	if value, ok := args[0].(string); ok {
		arg1 = value
	} else {
		return "", "", fmt.Errorf("Expected first argument to be string")
	}
	if value, ok := args[1].(string); ok {
		arg2 = value
	} else {
		return "", "", fmt.Errorf("Expected second argument to be string")
	}
	return arg1, arg2, nil
}
