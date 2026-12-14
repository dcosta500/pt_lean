import Law.Common

/-!
# DL 267/1980 (eleições para a Assembleia Legislativa Regional dos Açores), batch 003

## Articles formalized
art. 162 (termo de prazos).

## Modelling choices and readings
* Times of day are minutes after midnight; days are `Date.key`-comparable `Date`s.
* n.º 1: when the act involves a public entity or service, the last day of the time limit ends at the close of the
  service's normal hours (`fecho`, an input: the statute does not fix it generally). Earlier days are unaffected.
  When no public entity is involved the rule does not apply and this module imposes no time-of-day cut-off (the
  rule of the general law is outside this article).
* n.º 2: the secretarias judiciais' hours are two periods, 9:00-12:30 and 13:30-16:00, "para efeitos do artigo 24.º"
  (presentation of candidacies); the closing time of the last period (16:00) is the `fecho` for that purpose.
  Period ends are read as inclusive.

## Findings
None.

## Left out
Art. 24 itself (its 41st-day deadline is in another batch); it is only a parameter (`ultimoDia`) here.
-/

namespace Law.Acts.DL_267_1980.P003

/-- Source: DL 267/1980 [decreto] art. 162 n.º 2 (vigor 2006-09-01). Opening hours of the secretarias judiciais for
art. 24: 9:00-12:30 and 13:30-16:00 (minutes after midnight). -/
def secretariaAberta (minuto : Nat) : Bool :=
  decide (9 * 60 ≤ minuto ∧ minuto ≤ 12 * 60 + 30) || decide (13 * 60 + 30 ≤ minuto ∧ minuto ≤ 16 * 60)

/-- Source: DL 267/1980 [decreto] art. 162 n.º 2 (vigor 2006-09-01). Closing time of the secretarias judiciais for
art. 24: the end of the second period, 16:00. -/
def fechoSecretaria : Nat := 16 * 60

/-- Source: DL 267/1980 [decreto] art. 162 n.º 1 (vigor 2006-09-01). An act is within the time limit if it falls before
the last day, or on the last day and (when a public entity or service is involved) no later than the close of that
service's normal hours (`fecho`). -/
def actoEmPrazo (entidadePublica : Bool) (fecho : Nat) (ultimoDia dia : Date) (minuto : Nat) : Bool :=
  decide (dia < ultimoDia) || (dia == ultimoDia && (!entidadePublica || decide (minuto ≤ fecho)))

/-- Source: DL 267/1980 [decreto] art. 162 n.º 2 (vigor 2006-09-01). Presentation of candidacies (art. 24) at a
secretaria judicial: timely if before the last day, or on it no later than 16:00. -/
def apresentacaoEmPrazo (ultimoDia dia : Date) (minuto : Nat) : Bool :=
  actoEmPrazo true fechoSecretaria ultimoDia dia minuto

/-- Source: DL 267/1980 [decreto] art. 162 n.º 1 (vigor 2006-09-01). On the last day, an act after the service's
closing time is out of time. -/
theorem tarde_fora_de_prazo (fecho m : Nat) (d : Date) (h : fecho < m) :
    actoEmPrazo true fecho d d m = false := by
  have : ¬ d < d := fun h' => Nat.lt_irrefl _ h'
  simp [actoEmPrazo, this, Nat.not_le.mpr h]

/-- Source: DL 267/1980 [decreto] art. 162 n.º 2 (vigor 2006-09-01). The lunch break (12:31 to 13:29) is outside
the opening hours, though a filing at 13:00 on the last day is still in time (the cut-off is only the final 16:00). -/
theorem pausa_almoco_fechada_mas_em_prazo (d : Date) :
    secretariaAberta (13 * 60) = false ∧ apresentacaoEmPrazo d d (13 * 60) = true := by
  have : ¬ d < d := fun h' => Nat.lt_irrefl _ h'
  simp [secretariaAberta, apresentacaoEmPrazo, actoEmPrazo, fechoSecretaria, this]

end Law.Acts.DL_267_1980.P003
