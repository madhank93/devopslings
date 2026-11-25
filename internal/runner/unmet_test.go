package runner

import (
	"strings"
	"testing"
)

func TestUnmetMessagePerRequirement(t *testing.T) {
	msg := unmetMessage("x", []string{"apparmor", "beyla-arm64"})
	if !strings.Contains(msg, "lack AppArmor") {
		t.Errorf("apparmor line missing: %q", msg)
	}
	if !strings.Contains(msg, "x is blocked on beyla-arm64: see the reading") {
		t.Errorf("generic line missing: %q", msg)
	}
	if other := unmetMessage("y", []string{"cilium-kubernetes"}); strings.Contains(other, "AppArmor") {
		t.Errorf("non-apparmor requirement mentions AppArmor: %q", other)
	}
}
