import Law.Common

/-!
# Lei 97/2017 (restrictive measures of the UN / EU), batch 007

## Articles formalized
art. 8 (effects at approval, notification within 10 working days of approval, registered letter or equivalent
abroad to the listed addresses or the mandatary, fallback notice in the 2.ª série within 30 days of the act's
publication), 12 (import / export prior authorization: AT decides in the act's period or 60 days; silence has the
act's effect or else the CPA regime), 14 (default 3 working days of prior notice, 5 working days to report, default
content, all overridable by the act), 15 (prior authorization of fund transfers: 30 days unless the act fixes
another; silence: CPA unless the act fixes another effect), 21 (forwarding of complaints within 10 working days; no
adhesion of the State), 28 (prison frames 1-5 years, 5-8 years for n.º 1 e) with military / dual-use goods,
negligence 6 months - 2 years 6 months), 29 (legal persons: fines up to 1 % / 5 % of worldwide turnover, 8 M€ /
40 M€ when turnover cannot be determined, halved for negligence), 29-A (aggravation by one third of both limits),
34 (annual report by 31 March on the previous year).

Triaged: none.

## Modelling choices and readings
* Prison frames are in months (1 year = 12). Every limit of art. 28 is divisible by 3, so the one-third
  aggravation of art. 29-A is exact (`agravacao_exata`).
* Working days: Saturdays and Sundays are excluded; holidays are a parameter (`holiday : Date → Bool`), they are
  not in the DB text of this batch. Art. 8 n.º 4 says "30 dias" without "úteis" (unlike n.º 2): read as calendar
  days; any general counting rule of another act was not read and is not applied.
* Art. 29 n.os 3/4/6: art. 28 n.º 3 is an aggravated form of the conduct of n.º 1 e), so it is placed in the 5 %
  / 40 M€ tier with n.º 1 (reading). Art. 29 n.os 1 and 2 only refer to arts. 11.º and 90.º-A of the Código Penal
  (not read; not formalized beyond the reference).
* Fines are caps (maximums), kept exact in units of 10⁻⁵ cent (`Law.scaled`); halving is exact because the
  scaled values are multiples of 1000.
* Art. 29-A aggravates "as penas previstas no artigo 28.º" only: it does not reach the fines of art. 29 for legal
  persons (note, not a finding: the text is explicit).
* Art. 28 n.º 4 extends negligence to n.º 2, whose conducts are defined by an intent ("com a intenção de impedir");
  noted as a drafting oddity, it removes no rule.

## Results
* `teto_fixo_igual_ao_percentual_em_800M`: both fixed caps of art. 29 n.º 6 equal the percentage caps of n.os 3/4
  exactly at a turnover of 800 000 000 € (1 % of 800 M€ = 8 M€, 5 % = 40 M€); above it the percentage cap is higher,
  below it lower (`teto_percentual_vs_fixo`).
* `n3_minimo_igual_n1_maximo`, `n1_agravado_sobrepoe_n3`: the military/dual-use frame starts where the ordinary
  frame ends, and the aggravated ordinary frame (16-80 months) overlaps it.

## Findings
None.
-/

namespace Law.Acts.Lei_97_2017.P007

open Law

/-! ### Working-day arithmetic (holidays as parameter) -/

def prevDay (t : Date) : Date := Date.ofDays (t.toDays - 1)

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First working day at or after `t` (bounded search). -/
def nextWorkingDay (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, fuel + 1 => if isWorkingDay holiday t then t else nextWorkingDay holiday (t.addDays 1) fuel

/-- Last working day at or before `t` (bounded search). -/
def prevWorkingDay (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, fuel + 1 => if isWorkingDay holiday t then t else prevWorkingDay holiday (prevDay t) fuel

/-- The `n`-th working day after `t`. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addWorkingDays holiday (nextWorkingDay holiday (t.addDays 1) 366) n

/-- The `n`-th working day before `t`. -/
def subWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => subWorkingDays holiday (prevWorkingDay holiday (prevDay t) 366) n

/-! ### Art. 8 — effects, publication and notification -/

/-- Source: Lei 97/2017 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The act applying a measure takes effect on its
approval date (and is published in the 2.ª série). -/
def efeitosDesde (aprovacao : Date) : Date := aprovacao

/-- Source: Lei 97/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Last day to notify the addressee: 10 working days
from the approval. -/
def prazoNotificacao (holiday : Date → Bool) (aprovacao : Date) : Date :=
  addWorkingDays holiday aprovacao 10

/-- Addresses allowed for the registered letter (art. 8 n.º 3). -/
inductive Destino
  | domicilioPessoal | domicilioProfissional | sede | estabelecimento | mandatario
  deriving DecidableEq, Repr

inductive MeioNotificacao
  | cartaRegistadaAR          -- registered letter with acknowledgment of receipt
  | meioEquiparadoEstrangeiro -- equivalent means abroad
  | avisoDR                   -- notice in the 2.ª série
  deriving DecidableEq, Repr

/-- Source: Lei 97/2017 [corpo] art. 8 n.º 3 n.º 4 (vigor 1900-01-01). Means of notification: registered letter
(or equivalent abroad) to one of the listed addresses / the mandatary; notice in the DR when that was not possible
or the addressee's whereabouts are unknown. -/
def meioNotificacao (noEstrangeiro paradeiroDesconhecido notificacaoPessoalImpossivel : Bool) : MeioNotificacao :=
  if paradeiroDesconhecido || notificacaoPessoalImpossivel then .avisoDR
  else if noEstrangeiro then .meioEquiparadoEstrangeiro
  else .cartaRegistadaAR

/-- Source: Lei 97/2017 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The DR notice is published within 30 days of the
publication of the application act (calendar days, see header). -/
def prazoAvisoDR (publicacaoAto : Date) : Date := publicacaoAto.addDays 30

/-- Source: Lei 97/2017 [corpo] art. 8 n.º 2 n.º 4 (vigor 1900-01-01). Whether a notification was made in time,
by its means. -/
def notificacaoTempestiva (holiday : Date → Bool) (aprovacao publicacaoAto data : Date)
    (meio : MeioNotificacao) : Bool :=
  match meio with
  | .avisoDR => decide (data ≤ prazoAvisoDR publicacaoAto)
  | _ => decide (data ≤ prazoNotificacao holiday aprovacao)

/-! ### Arts. 12 and 15 — prior authorizations -/

/-- Effect of the authority's silence. -/
inductive EfeitoSilencio
  | fixadoNoAto   -- the effect laid down in the act approving the measure
  | regimeCPA     -- the CPA regime on breach of the duty to decide
  deriving DecidableEq, Repr

/-- Source: Lei 97/2017 [corpo] art. 12 n.º 2 (vigor 1900-01-01). AT decides an import / export authorization in
the period fixed by the application act or, failing that, 60 days. -/
def prazoDecisaoImportExport (prazoNoAto : Option Nat) : Nat := prazoNoAto.getD 60

/-- Source: Lei 97/2017 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Silence has the effect in the act approving the
measure, or else the CPA regime. -/
def efeitoSilencioImportExport (atoPreveEfeito : Bool) : EfeitoSilencio :=
  if atoPreveEfeito then .fixadoNoAto else .regimeCPA

/-- Source: Lei 97/2017 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Authorization of fund transfers: 30 days unless
the act fixes a different period. -/
def prazoDecisaoFundos (prazoNoAto : Option Nat) : Nat := prazoNoAto.getD 30

/-- Source: Lei 97/2017 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Silence: CPA regime unless the act fixes another
effect. -/
def efeitoSilencioFundos (atoPreveEfeito : Bool) : EfeitoSilencio :=
  if atoPreveEfeito then .fixadoNoAto else .regimeCPA

/-- Silence rules of arts. 12 n.º 3 and 15 n.º 2 coincide; only the default periods differ (60 vs 30 days). -/
theorem silencio_igual_prazos_diferem :
    (∀ b, efeitoSilencioImportExport b = efeitoSilencioFundos b) ∧
    prazoDecisaoImportExport none = 2 * prazoDecisaoFundos none := by
  refine ⟨fun b => ?_, rfl⟩
  cases b <;> rfl

/-! ### Art. 14 — information and prior notification of fund transfers -/

/-- Content items required by default (art. 14 n.º 2 c)). -/
structure ConteudoComunicacao where
  partesEIntervenientes : Bool
  montante : Bool
  origem : Bool
  destino : Bool
  finalidade : Bool
  data : Bool

/-- Source: Lei 97/2017 [corpo] art. 14 n.º 1 n.º 2 (vigor 1900-01-01). Default (overridable by the act) number of
working days of prior notice (a) and for reporting (b). -/
def antecedenciaNotificacao (noAto : Option Nat) : Nat := noAto.getD 3
def prazoComunicacao (noAto : Option Nat) : Nat := noAto.getD 5

/-- Source: Lei 97/2017 [corpo] art. 14 n.º 2 a) (vigor 1900-01-01). Last day for the prior notification: 3 working
days (by default) before execution / receipt of the transfer. -/
def ultimoDiaNotificacaoPrevia (holiday : Date → Bool) (noAto : Option Nat) (execucao : Date) : Date :=
  subWorkingDays holiday execucao (antecedenciaNotificacao noAto)

/-- Source: Lei 97/2017 [corpo] art. 14 n.º 2 b) (vigor 1900-01-01). Last day to report the transfer: 5 working days
(by default) after execution / receipt. -/
def ultimoDiaComunicacao (holiday : Date → Bool) (noAto : Option Nat) (execucao : Date) : Date :=
  addWorkingDays holiday execucao (prazoComunicacao noAto)

/-- Source: Lei 97/2017 [corpo] art. 14 n.º 1 c) n.º 2 c) (vigor 1900-01-01). Content is complete: the act's own
content rule if it sets one, otherwise all six default items. -/
def conteudoCompleto (regraDoAto : Option (ConteudoComunicacao → Bool)) (c : ConteudoComunicacao) : Bool :=
  match regraDoAto with
  | some r => r c
  | none => c.partesEIntervenientes && c.montante && c.origem && c.destino && c.finalidade && c.data

/-- Example: with no holidays, a transfer executed on Monday 2026-12-14 must be notified by Wednesday 2026-12-09
and reported by Monday 2026-12-21. -/
example : ultimoDiaNotificacaoPrevia (fun _ => false) none ⟨2026, 12, 14⟩ = ⟨2026, 12, 9⟩ := by decide +kernel
example : ultimoDiaComunicacao (fun _ => false) none ⟨2026, 12, 14⟩ = ⟨2026, 12, 21⟩ := by decide +kernel

/-! ### Art. 21 — UN / EU acts -/

/-- Source: Lei 97/2017 [corpo] art. 21 n.º 2 n.º 3 (vigor 1900-01-01). The national authority forwards a complaint
against a UN / EU act within 10 working days of its presentation; forwarding does not mean the State adheres to it
(`adesaoDoEstado` is always false). -/
def prazoRemessaReclamacao (holiday : Date → Bool) (apresentacao : Date) : Date :=
  addWorkingDays holiday apresentacao 10

def adesaoDoEstado (_remetida : Bool) : Bool := false

/-! ### Arts. 28 and 29-A — prison frames (months) -/

structure Moldura where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

inductive Crime
  | n1        -- art. 28 n.º 1 (any alínea) and n.º 2 (same penalty)
  | n3        -- n.º 1 e) with EU Common Military List / dual-use goods
  deriving DecidableEq, Repr

/-- Source: Lei 97/2017 [corpo] art. 28 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 2025-12-24). Prison frame in months:
1-5 years (n.os 1, 2), 5-8 years (n.º 3), 6 months - 2 years 6 months for negligence (n.º 4). -/
def molduraBase (c : Crime) (negligencia : Bool) : Moldura :=
  if negligencia then ⟨6, 30⟩
  else match c with
    | .n1 => ⟨12, 60⟩
    | .n3 => ⟨60, 96⟩

/-- Source: Lei 97/2017 [corpo] art. 29-A (vigor 1900-01-01). Both limits raised by one third when committed by an
official in office or in the context of a criminal association. -/
def molduraArt28 (c : Crime) (negligencia funcionario associacaoCriminosa : Bool) : Moldura :=
  let m := molduraBase c negligencia
  if funcionario || associacaoCriminosa then ⟨m.min + m.min / 3, m.max + m.max / 3⟩ else m

theorem agravacao_exata : ∀ c neg, (molduraBase c neg).min % 3 = 0 ∧ (molduraBase c neg).max % 3 = 0 := by
  intro c neg; cases c <;> cases neg <;> decide

theorem n3_minimo_igual_n1_maximo : (molduraBase .n3 false).min = (molduraBase .n1 false).max := by decide

/-- The aggravated ordinary frame (16-80 months) reaches into the military / dual-use frame (60-96). -/
theorem n1_agravado_sobrepoe_n3 :
    molduraArt28 .n1 false true false = ⟨16, 80⟩ ∧
    (molduraBase .n3 false).min < (molduraArt28 .n1 false true false).max := by decide

/-- Negligence makes the frame independent of the n.º 3 aggravation. -/
theorem negligencia_ignora_n3 : ∀ f a, molduraArt28 .n1 true f a = molduraArt28 .n3 true f a := by
  intro f a; cases f <;> cases a <;> decide

/-! ### Art. 29 — fines for legal persons -/

inductive InfracaoPC
  | art28n1 | art28n2a | art28n2b | art28n2c | art28n2d | art28n3
  deriving DecidableEq, Repr

/-- Source: Lei 97/2017 [corpo] art. 29 n.º 3 n.º 4 (vigor 2025-12-24). Rate of worldwide turnover: 1 % for art. 28
n.º 2 c), d); 5 % for n.º 1 and n.º 2 a), b) (n.º 3 read with n.º 1). Milli-percent. -/
def taxaVolumeNegocios : InfracaoPC → Rate
  | .art28n2c | .art28n2d => 1000
  | _ => 5000

/-- Source: Lei 97/2017 [corpo] art. 29 n.º 6 (vigor 2025-12-24). Fixed caps when turnover cannot be determined:
8 000 000 € (n.º 2 c), d)) and 40 000 000 € (the others). Cents. -/
def tetoFixo : InfracaoPC → Cents
  | .art28n2c | .art28n2d => 800000000
  | _ => 4000000000

/-- Source: Lei 97/2017 [corpo] art. 29 n.º 3 n.º 4 n.º 5 n.º 6 n.º 7 (vigor 2025-12-24). Maximum fine in units of
10⁻⁵ cent: share of the previous year's worldwide turnover (from the last approved individual or consolidated
accounts) when determinable, else the fixed cap; halved for negligence. -/
def multaMaxima (i : InfracaoPC) (volumeNegocios : Option Cents) (negligencia : Bool) : Int :=
  let teto := match volumeNegocios with
    | some v => scaled v (taxaVolumeNegocios i)
    | none => tetoFixo i * 100000
  if negligencia then teto / 2 else teto

theorem teto_fixo_igual_ao_percentual_em_800M :
    ∀ i, multaMaxima i (some 80000000000) false = multaMaxima i none false := by
  intro i; cases i <;> decide

theorem teto_percentual_vs_fixo (i : InfracaoPC) (v : Cents) :
    (multaMaxima i (some v) false > multaMaxima i none false ↔ v > 80000000000) ∧
    (multaMaxima i (some v) false < multaMaxima i none false ↔ v < 80000000000) := by
  unfold Cents at *
  cases i <;> simp only [multaMaxima, scaled, taxaVolumeNegocios, tetoFixo, Bool.false_eq_true, if_false] <;> constructor <;> omega

/-- Negligence halving is exact (no rounding) for both kinds of cap. -/
theorem negligencia_metade_exata (i : InfracaoPC) (v : Option Cents) :
    2 * multaMaxima i v true = multaMaxima i v false := by
  unfold Cents at *
  cases i <;> cases v <;> simp only [multaMaxima, scaled, taxaVolumeNegocios, tetoFixo, Bool.false_eq_true, if_true, if_false] <;> omega

/-! ### Art. 34 — reports -/

/-- Source: Lei 97/2017 [corpo] art. 34 n.º 1 (vigor 1900-01-01). The yearly report on year `y` is due to the
Foreign Minister by 31 March of `y + 1`. -/
def prazoRelatorio (anoAnalisado : Nat) : Date := ⟨anoAnalisado + 1, 3, 31⟩

/-- Source: Lei 97/2017 [corpo] art. 34 n.º 1 n.º 2 (vigor 1900-01-01). A report on year `y` delivered on `d` is on
time; reports of executing entities (n.º 2) are only on request and carry no deadline here. -/
def relatorioTempestivo (anoAnalisado : Nat) (entrega : Date) : Bool :=
  decide (entrega ≤ prazoRelatorio anoAnalisado)

end Law.Acts.Lei_97_2017.P007
