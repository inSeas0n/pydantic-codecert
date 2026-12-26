/-
  BugInjection H5 Witness (`PR #13972`):
  `Decimal("1234.5")` violates `max_whole_digits = 5 - 2 = 3` when `decimal_places_validator` omits `max_digits`.
-/
import PydanticCodeCert.Spec.NumericFractionBounds

namespace PydanticCodeCert.BugInjection.Historical.H5

open PydanticCodeCert.Spec.P1

def decWholeAttackW : DecimalCheckInput :=
  { rawPlaces := 1, rawDigits := 5, normPlaces := 1, normDigits := 5
    maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }

def decBenignW : DecimalCheckInput :=
  { rawPlaces := 2, rawDigits := 5, normPlaces := 2, normDigits := 5
    maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }

end PydanticCodeCert.BugInjection.Historical.H5
