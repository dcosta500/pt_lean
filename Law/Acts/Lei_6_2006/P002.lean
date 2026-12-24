import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 6/2006 (Novo Regime do Arrendamento Urbano), batch 002

## Formalized
* art. 58 (death of the tenant in a lease for non-housing purposes), art. 63 (legislative authorisation: 120 days and
  the criteria for "prédio devoluto"), art. 64 (deadlines for complementary legislation), art. 65 (entry into force).

## Modelling choices and readings
* Dates are `Law.Date`. The publication date is the one in the title of the act, 2006-02-27.
* Art. 58 n.º 1 "há mais de três anos": joint exploitation must have begun strictly more than three
  calendar years before the death. "Nos três meses posteriores ao decesso": the communication may be
  made from the day of the death to the same day three months later (clamped to the last day of the
  month when that day does not exist), or to the next working day if that one is a Sunday or holiday
  (DL 47344/1966 [anexo] art. 279 c) and e)).
* The text does not say what happens if that communication is late. The module reads it as a
  condition of the transmission, so a late one ends the lease. The other reading: the transmission
  comes from n.º 1 alone ("O sucessor com direito à transmissão" already has the right), and a late
  communication only gives the landlord compensation for the damage.
* Arts. 63 and 64 give "120 dias" / "180 dias" without saying from when. The start is a parameter;
  the two natural readings are publication and entry into force of the articles (the day after
  publication, art. 65 n.º 1). An end on a Sunday or holiday passes to the next working day. Only
  the 180 days counted from the entry into force do: Sunday, 27 August 2006, to Monday. The other
  ends are Tuesday, 27 June, Wednesday, 28 June, and Saturday, 26 August, which counts as a working
  day in art. 279 e).
* Art. 63 n.º 3 b) i) to iii): the criteria the future decree must adopt are encoded as the test of "devoluto".
  "Durante um ano" is read as at least 365 days of vacancy. Art. 63 n.º 3 b) iii) lists exclusions "entre outros", so
  the other exclusions are an input `outraExclusao`.

## What the theorems show
* Counted from publication, the 120-day period of arts. 63 and 64 n.º 1 ends on the very day the rest of the law
  enters into force (`prazo120_fim_no_dia_da_vigencia_geral`); counted from entry into force of those articles it
  ends one day later (`prazo120_desde_vigencia_um_dia_depois`).
* Art. 58: if the primitive tenant dies and the successor has not exploited the establishment for more than three
  years, no communication can save the lease (`art58_sem_tres_anos_termina`).

## Findings
None.

## Left out
The measures of the future decree on obras coercivas (63 n.º 2), which are not computable; how
vacancy is detected, by whom and by what procedure (63 n.º 3 c)); and the lists of matters of arts.
63 n.º 1 and 64.
-/

namespace Law.Acts.Lei_6_2006.P002

open Law
open Law.Prazos (addMonths passaFim)

/-- Publication date in the title of the act (Diário da República n.º 41/2006, 2006-02-27). -/
def publicacao : Date := ⟨2006, 2, 27⟩

/-! ## Art. 58 — death of the tenant, non-housing lease -/

/-- Facts about the successor of the primitive tenant of a lease for non-housing purposes. -/
structure Sucessor where
  /-- Date on which the successor began to exploit, together with the primitive tenant, an establishment operating in
  the leased premises; `none` if there is no such joint exploitation. -/
  inicioExploracaoEmComum : Option Date
  /-- Date on which the successor told the landlord of the will to continue the exploitation; `none` if never. -/
  comunicacao : Option Date

/-- Source: Lei 6/2006 [decreto] art. 58 n.º 1 (vigor 1900-01-01). The successor has exploited the establishment in
common with the primitive tenant for more than three years at the date of death. -/
def exploraHaMaisDeTresAnos (morte : Date) (s : Sucessor) : Bool :=
  match s.inicioExploracaoEmComum with
  | some i => decide (addMonths i 36 < morte)
  | none => false

/-- Source: Lei 6/2006 [decreto] art. 58 n.º 2 (vigor 1900-01-01). Last day to tell the landlord: three months after
the death, or the next working day. -/
def limiteComunicacao (morte : Date) : Date := passaFim (addMonths morte 3)

/-- Source: Lei 6/2006 [decreto] art. 58 n.º 2 (vigor 1900-01-01). The communication was made within the three months
after the death. -/
def comunicouAtempo (morte : Date) (s : Sucessor) : Bool :=
  match s.comunicacao with
  | some c => decide (morte ≤ c ∧ c ≤ limiteComunicacao morte)
  | none => false

/-- Source: Lei 6/2006 [decreto] art. 58 n.º 1 e 2 (vigor 1900-01-01). The lease for non-housing purposes ends with the
death of the primitive tenant unless there is a successor with more than three years of joint exploitation who told the
landlord in time of the will to continue. Returns `true` when the lease continues (is transmitted). -/
def arrendamentoContinua (morte : Date) (s : Sucessor) : Bool :=
  exploraHaMaisDeTresAnos morte s && comunicouAtempo morte s

/-- Without more than three years of joint exploitation the lease ends, whatever the communication. -/
theorem art58_sem_tres_anos_termina (morte : Date) (s : Sucessor)
    (h : exploraHaMaisDeTresAnos morte s = false) : arrendamentoContinua morte s = false := by
  simp [arrendamentoContinua, h]

/-- Example: joint exploitation since 2000-01-10, death on 2003-01-10 (exactly three years, not more): lease ends. -/
example : arrendamentoContinua ⟨2003, 1, 10⟩ ⟨some ⟨2000, 1, 10⟩, some ⟨2003, 2, 1⟩⟩ = false := by decide +kernel
/-- One day more than three years, communicated on the last day: the lease continues. -/
example : arrendamentoContinua ⟨2003, 1, 11⟩ ⟨some ⟨2000, 1, 10⟩, some ⟨2003, 4, 11⟩⟩ = true := by decide +kernel
/-- One day late: the lease ends. -/
example : arrendamentoContinua ⟨2003, 1, 11⟩ ⟨some ⟨2000, 1, 10⟩, some ⟨2003, 4, 12⟩⟩ = false := by decide +kernel
/-- Death on 8 March 2025: the three months end on Sunday, 8 June, and pass to Monday. -/
example : arrendamentoContinua ⟨2025, 3, 8⟩ ⟨some ⟨2000, 1, 10⟩, some ⟨2025, 6, 9⟩⟩ = true ∧
    arrendamentoContinua ⟨2025, 3, 8⟩ ⟨some ⟨2000, 1, 10⟩, some ⟨2025, 6, 10⟩⟩ = false := by
  decide +kernel

/-! ## Art. 65 — entry into force -/

/-- The two parts of the law for the purposes of entry into force. -/
inductive ParteDaLei | artigos63e64 | restante
  deriving DecidableEq, Repr

/-- Source: Lei 6/2006 [decreto] art. 65 n.º 1 e 2 (vigor 1900-01-01). Arts. 63 and 64 enter into force the day after
publication; the other provisions 120 days after publication. -/
def entradaEmVigor (pub : Date) : ParteDaLei → Date
  | .artigos63e64 => pub.addDays 1
  | .restante => pub.addDays 120

/-! ## Arts. 63 and 64 — authorisation and deadlines -/

/-- From when the period of days of arts. 63 and 64 is counted (the text does not say). -/
inductive InicioPrazo | publicacao | entradaEmVigorDosArtigos
  deriving DecidableEq, Repr

/-- Start date of the period under each reading. -/
def inicio (pub : Date) : InicioPrazo → Date
  | .publicacao => pub
  | .entradaEmVigorDosArtigos => entradaEmVigor pub .artigos63e64

/-- Source: Lei 6/2006 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Last day for the Government to approve the decrees
on obras coercivas and on the fiscal concept of prédio devoluto: 120 days. -/
def limiteAutorizacao (pub : Date) (r : InicioPrazo) : Date :=
  passaFim ((inicio pub r).addDays 120)

/-- Source: Lei 6/2006 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Last day for the decrees-law on rendimento anual
bruto corrigido, coeficiente de conservação and subsídio de renda: 120 days. -/
def limiteDecretosLeiArt64 (pub : Date) (r : InicioPrazo) : Date :=
  passaFim ((inicio pub r).addDays 120)

/-- Source: Lei 6/2006 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Last day for the legislative initiatives on state
urban property, real-estate and pension funds, observatory and database, and shopping centres: 180 days. -/
def limiteIniciativasArt64 (pub : Date) (r : InicioPrazo) : Date :=
  passaFim ((inicio pub r).addDays 180)

/-- Source: Lei 6/2006 [decreto] art. 63 n.º 1, art. 64 n.º 1 e 2 (vigor 1900-01-01). The Government is late for a
deadline when it has passed without the act, or the act came after it. -/
def emAtraso (limite hoje : Date) (aprovado : Option Date) : Bool :=
  match aprovado with
  | some d => decide (limite < d)
  | none => decide (limite < hoje)

/-- Counted from publication, the 120 days end on 2006-06-27, the same day the rest of the law enters into force. -/
theorem prazo120_fim_no_dia_da_vigencia_geral :
    limiteAutorizacao publicacao .publicacao = ⟨2006, 6, 27⟩ ∧
    limiteAutorizacao publicacao .publicacao = entradaEmVigor publicacao .restante := by
  decide +kernel

/-- Counted from entry into force of arts. 63 and 64, the 120 days end one day later than from publication
(2006-06-28). -/
theorem prazo120_desde_vigencia_um_dia_depois :
    (limiteAutorizacao publicacao .publicacao).addDays 1 = limiteAutorizacao publicacao .entradaEmVigorDosArtigos ∧
    limiteDecretosLeiArt64 publicacao .entradaEmVigorDosArtigos = limiteAutorizacao publicacao .entradaEmVigorDosArtigos := by
  decide +kernel

/-- The 180-day period ends on 2006-08-26 counted from publication, 60 days after the 120-day one. -/
theorem prazo180_desde_publicacao :
    limiteIniciativasArt64 publicacao .publicacao = ⟨2006, 8, 26⟩ ∧
    (limiteDecretosLeiArt64 publicacao .publicacao).addDays 60 = ⟨2006, 8, 26⟩ := by
  decide +kernel

/-- Counted from the entry into force of art. 64, the 180 days end on Sunday, 27 August 2006. -/
theorem prazo180_desde_vigencia_passa_a_segunda :
    limiteIniciativasArt64 publicacao .entradaEmVigorDosArtigos = ⟨2006, 8, 28⟩ := by
  decide +kernel

/-! ## Art. 63 n.º 3 — criteria for "prédio devoluto" -/

/-- Facts about an urban building or autonomous unit. -/
structure Predio where
  /-- Consecutive days it has been unoccupied. -/
  diasDesocupado : Nat
  /-- No contract in force with providers of essential public services, or no billing of water, electricity, gas and
  telecommunications consumption (n.º 3 b) ii)). -/
  semContratosNemConsumos : Bool
  /-- Destined for housing for short periods at beach, countryside, spa or other holiday places, for temporary letting
  or own use (n.º 3 b) iii)). -/
  habitacaoDeVilegiatura : Bool
  /-- Any other exclusion the decree adopts ("entre outros"). -/
  outraExclusao : Bool

/-- Source: Lei 6/2006 [decreto] art. 63 n.º 3 b) ii) (vigor 1900-01-01). Absence of service contracts or consumption
billing is an indication (not proof) of vacancy. -/
def indicioDeDesocupacao (p : Predio) : Bool := p.semContratosNemConsumos

/-- Source: Lei 6/2006 [decreto] art. 63 n.º 3 b) i) e iii) (vigor 1900-01-01). The criteria the decree on the fiscal
concept of devoluto must contain: unoccupied for one year (read as 365 days), and not a holiday-place dwelling or
another excluded building. -/
def devoluto (p : Predio) : Bool :=
  decide (365 ≤ p.diasDesocupado) && !p.habitacaoDeVilegiatura && !p.outraExclusao

/-- A holiday dwelling is never devoluto under these criteria, however long it is vacant. -/
theorem vilegiatura_nunca_devoluto (p : Predio) (h : p.habitacaoDeVilegiatura = true) : devoluto p = false := by
  simp [devoluto, h]

end Law.Acts.Lei_6_2006.P002
