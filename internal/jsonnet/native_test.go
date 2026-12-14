package jsonnet

import (
	"fmt"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/vshn/espejote/internal/bcrypt"
)

func Test_jsonnetBcrypt(t *testing.T) {
	password := "thepassword"
	salt := "IV3UaP1bJE8kMyZV"

	hp, err := jsonnetBcrypt([]any{password, salt})
	assert.NoError(t, err)
	hpString, ok := hp.(string)
	assert.True(t, ok)

	err = bcrypt.CompareHashAndPassword([]byte(hpString), []byte(password))
	assert.NoError(t, err)
}

func Test_jsonnetBcrypt_Repeatable(t *testing.T) {
	password := "thepassword"
	salt := "IV3UaP1bJE8kMyZV"

	hp, err := jsonnetBcrypt([]any{password, salt})
	assert.NoError(t, err)
	hpString, ok := hp.(string)
	assert.True(t, ok)

	err = bcrypt.CompareHashAndPassword([]byte(hpString), []byte(password))
	assert.NoError(t, err)

	hp2, err := jsonnetBcrypt([]any{password, salt})
	assert.NoError(t, err)
	assert.Equal(t, hp, hp2)
}

func Test_jsonnetBcrypt_InvalidArgs(t *testing.T) {
	_, err := jsonnetBcrypt([]any{"password"})
	assert.ErrorContains(t, err, "Expected two arguments")
}

func Test_jsonnetBcrypt_BcryptError(t *testing.T) {
	_, err := jsonnetBcrypt([]any{"password", ""})
	assert.Equal(t, bcrypt.ErrIncorrectSaltLength, err)
}

func Test_ipVersion(t *testing.T) {
	cases := []struct {
		Input       []any
		Output      float64
		ErrContains string
	}{
		{
			Input:  []any{"127.0.0.1"},
			Output: 4,
		},
		{
			Input:  []any{"::1"},
			Output: 6,
		},
		{
			Input:       []any{"invalid"},
			Output:      0,
			ErrContains: "unable to parse IP",
		},
	}
	for _, c := range cases {
		a, err := ipVersion(c.Input)
		if c.ErrContains != "" {
			assert.ErrorContains(t, err, c.ErrContains)
		} else {
			assert.NoError(t, err)
		}
		assert.Equal(t, c.Output, a)
	}
}

func Test_isPrivateIP(t *testing.T) {
	cases := []struct {
		Input       []any
		Output      bool
		ErrContains string
	}{
		{
			Input:  []any{"127.0.0.1"},
			Output: false,
		},
		{
			Input:  []any{"10.0.0.1"},
			Output: true,
		},
		{
			Input:  []any{"fc00::1"},
			Output: true,
		},
		{
			Input:  []any{"2001:0db8:85a3:0000:0000:8a2e:0370:7334"},
			Output: false,
		},
		{
			Input:       []any{"invalid"},
			Output:      false,
			ErrContains: "unable to parse IP",
		},
	}
	for _, c := range cases {
		a, err := isPrivateIP(c.Input)
		if c.ErrContains != "" {
			assert.ErrorContains(t, err, c.ErrContains)
		} else {
			assert.NoError(t, err)
		}
		assert.Equal(t, c.Output, a)
	}
}

func Test_inCIDR(t *testing.T) {
	cases := []struct {
		Input     []any
		Output    bool
		ExpectErr bool
	}{
		{
			Input:  []any{"192.168.1.1", "192.168.1.0/24"},
			Output: true,
		},
		{
			Input:  []any{"192.168.2.1", "192.168.1.0/24"},
			Output: false,
		},
		{
			Input:  []any{"2001:db8::1", "2001:db8::/32"},
			Output: true,
		},
		{
			Input:     []any{"invalid", "192.168.1.0/24"},
			Output:    false,
			ExpectErr: true,
		},
		{
			Input:     []any{"192.168.1.1", "invalid"},
			Output:    false,
			ExpectErr: true,
		},
	}
	for _, c := range cases {
		a, err := inCIDR(c.Input)
		if c.ExpectErr {
			assert.Error(t, err)
		} else {
			assert.NoError(t, err)
		}
		assert.Equal(t, c.Output, a)
	}
}

func Test_oneStringArgument(t *testing.T) {
	cases := []struct {
		Input  []any
		Output string
		Err    error
	}{
		{
			Input:  []any{"foo"},
			Output: "foo",
			Err:    nil,
		},
		{
			Input:  []any{1},
			Output: "",
			Err:    fmt.Errorf("Expected argument to be string"),
		},
		{
			Input:  []any{},
			Output: "",
			Err:    fmt.Errorf("Expected one argument"),
		},
	}
	for _, c := range cases {
		a, err := oneStringArgument(c.Input)
		assert.Equal(t, c.Err, err)
		assert.Equal(t, c.Output, a)
	}
}

func Test_twoStringArguments(t *testing.T) {
	cases := []struct {
		Input  []any
		Output []string
		Err    error
	}{
		{
			Input:  []any{"foo", "bar"},
			Output: []string{"foo", "bar"},
			Err:    nil,
		},
		{
			Input:  []any{1, 2},
			Output: []string{"", ""},
			Err:    fmt.Errorf("Expected first argument to be string"),
		},
		{
			Input:  []any{"foo", 2},
			Output: []string{"", ""},
			Err:    fmt.Errorf("Expected second argument to be string"),
		},
		{
			Input:  []any{},
			Output: []string{"", ""},
			Err:    fmt.Errorf("Expected two arguments"),
		},
	}
	for _, c := range cases {
		a1, a2, err := twoStringArguments(c.Input)
		assert.Equal(t, c.Err, err)
		assert.Equal(t, c.Output, []string{a1, a2})
	}
}
