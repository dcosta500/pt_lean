import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto 48770/1968, Anexo II (model regulation of parish cemeteries), batch 014

## Articles formalized (ctx `anexo2`)
* 27 (notion of trasladação; § único: before five years after inhumation only remains in lead or zinc coffins).
* 29 (trasladação needs police authorisation; § único: who may request it).
* 31 (trasladações exempt from alvará: death less than 48 hours ago and burial in the same concelho, or transfers
  of grave inside the parish cemetery).
* 35 (deadline to pay the concession fee, sisa receipt; § 1 early inhumation with deposit and request within
  eight days; § 2 consequences of missing the deadlines).
* 42 (abandoned jazigos: unknown concessionaires, more than ten years without exercising rights, sixty days after
  the edicts; § 1 start of the ten years; § 2 sign on the jazigo).
* 43 (after the sixty days the file goes to the presidente da Câmara; declaration after deliberation of the Câmara).
* 52 (minimum size of a jazigo de capela: 1,50 m front, 2,30 m depth).
* 54 (conservation works at least every eight years; § 1 notice with deadline; § 2 works ordered by the Junta,
  joint and several liability; § 3 extension; § 4 no defence of missing notice without a declared address).

Triaged: none (empty triage file).

## Modelling choices and readings
* Dates use `Law.Date`. "Decorridos n anos" is reached on the anniversary date (`anniv`, same day and month, n years
  later), compared through `Date.key`; a 29 February start therefore ends on 1 March in a common year.
  Periods in days are counted on `Date.toDays`.
* Art. 35 leaves the payment period blank ("é de ... dias"): Anexo II is a model text to be completed by each parish,
  so the period is a parameter `prazoPagamento`. The same placeholder appears in art. 31 ("cemitério paroquial
  de ..."); it is irrelevant to the rule. These are template blanks, not findings.
* Art. 29 § único, "a maioria dos descendentes do finado (maiores ou emancipados)": a strict majority of the adult
  or emancipated descendants. Two readings of "na falta de todos" when the only descendants are minors:
  `leituraA` (minors are not counted; the nearest relative may request) and `leituraB` (minor descendants exist, so
  the relative is excluded, but no majority of adults can be formed). They differ exactly in that case
  (`leituras29_diferem`); under `leituraB` only the testamenteiro may then request. Default: `leituraA`.
* Art. 42: the ten years must be exceeded at the date of the citation by edicts (the edicts presuppose an abandonment
  already constituted); the start (§ 1) is the latest of the last inhumation and the most recent conservation or
  improvement works; other acts of the owners and civil-law interruptions are a `Bool` input (`interrupcaoCivil`).
* Art. 42: the sixty days to claim the jazigo end passed from a Sunday or holiday (Código Civil
  arts. 279 e) and 296), also for the declaration of art. 43; the ten years are a duration and do
  not pass. The other reading: the sixty days do not pass either, as their end completes a
  prescription.
* Art. 54: "sempre que as circunstâncias o imponham" and "urgência" are `Bool` inputs; the extension of § 3 is an
  optional new deadline date.

## Notes (not findings)
* Art. 42 § 1 restarts the ten years with the most recent works "que nas mencionadas construções tenham sido feitas",
  without saying by whom. Works ordered by the Junta under art. 54 § 2 at the expense of the concessionaires
  therefore also restart the abandonment period if read literally (`obrasJunta_reiniciam`); a reading limited to
  works by the owners avoids this. This is a reading question, not reported as a finding.
* `conservacao_impede_abandono`: concessionaires who keep the eight-year conservation cycle of art. 54 can never
  reach the ten years of art. 42.
* Art. 29 has the misprint "sertão requeridas" (for "serão"); no effect.

## Findings
None.

## Left out
* Art. 42 § 2 and art. 43 § único (sign on the jazigo, publicity of the declaration) are encoded only as required
  formalities (`Bool`), the publication channels being descriptive.
-/

namespace Law.Acts.Decreto_48770_1968.P014

open Law
open Law.Prazos (calendario ccOpen ccEff ccEnd roll_ge)

/-- The date `n` years after `t` (same day and month). -/
def anniv (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

theorem anniv_key (t : Date) (n : Nat) : (anniv t n).key = t.key + n * 10000 := by
  unfold anniv Date.key; simp only; rw [Nat.add_mul]; omega

/-- `n` years have elapsed from `t` on date `hoje`. -/
def anosDecorridos (t : Date) (n : Nat) (hoje : Date) : Bool := (anniv t n).key ≤ hoje.key

/-! ## Art. 27 -/

/-- Kinds of removal of a body. -/
inductive Remocao where
  /-- removal of remains already inhumed to another place -/
  | restosInumados
  /-- removal of a corpse not yet inhumed -/
  | cadaverPorInumar
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 27 (vigor 1900-01-01). Whether a removal is a trasladação: any removal
of inhumed remains to another place; a corpse not yet inhumed only when taken to a cemetery of a locality other than
that of the death. -/
def eTrasladacao (r : Remocao) (outroLocal localidadeDiferenteDoObito : Bool) : Bool :=
  match r with
  | .restosInumados => outroLocal
  | .cadaverPorInumar => localidadeDiferenteDoObito

/-- Source: Decreto 48770/1968 [anexo2] art. 27 § único (vigor 1900-01-01). Time condition for moving remains already
inhumed: before five years after the inhumation only if they are in lead or zinc coffins duly protected. -/
def trasladacaoRestosPermitida (inumacao hoje : Date) (caixaoChumboZincoResguardado : Bool) : Bool :=
  anosDecorridos inumacao 5 hoje || caixaoChumboZincoResguardado

/-- Once allowed at some date, the time condition stays met later. -/
theorem trasladacao27_mono (i h h' : Date) (c : Bool) (hle : h.key ≤ h'.key)
    (hp : trasladacaoRestosPermitida i h c = true) : trasladacaoRestosPermitida i h' c = true := by
  unfold trasladacaoRestosPermitida anosDecorridos at *
  cases c <;> simp_all <;> omega

/-! ## Art. 29 -/

/-- Family situation of the deceased relevant to art. 29 § único. -/
structure Familia where
  conjugeSobrevivo : Bool
  /-- number of descendants who are adults or emancipated -/
  descendentesMaiores : Nat
  /-- number of minor non-emancipated descendants -/
  descendentesMenores : Nat
  deriving Repr

/-- Who files the request. -/
inductive Requerente where
  | conjuge
  /-- a group of adult/emancipated descendants, with its size -/
  | descendentes (n : Nat)
  | parenteMaisProximo
  /-- the testamenteiro, acting to fulfil a testamentary disposition (`Bool`) -/
  | testamenteiro (cumpreDisposicao : Bool)
  deriving Repr

/-- Readings of "na falta de todos" in art. 29 § único. -/
inductive Leitura29 where
  /-- minor descendants are not counted: no adult descendant = absence of descendants -/
  | leituraA
  /-- any descendant, even a minor, excludes the nearest relative -/
  | leituraB
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 29 § único (vigor 1900-01-01). Standing to request a trasladação:
surviving spouse; failing him, a majority of the adult or emancipated descendants; failing all, the nearest relative;
and the testamenteiro in fulfilment of a testamentary disposition. -/
def legitimidade (l : Leitura29) (f : Familia) : Requerente → Bool
  | .conjuge => f.conjugeSobrevivo
  | .descendentes n =>
      !f.conjugeSobrevivo && n ≤ f.descendentesMaiores && f.descendentesMaiores < 2 * n
  | .parenteMaisProximo =>
      !f.conjugeSobrevivo && f.descendentesMaiores == 0 &&
        (l == .leituraA || f.descendentesMenores == 0)
  | .testamenteiro c => c

/-- Source: Decreto 48770/1968 [anexo2] art. 29 (vigor 1900-01-01). A trasladação may take place only on request of a
person with standing and with the authorisation of the competent police authority. -/
def trasladacaoAutorizada (l : Leitura29) (f : Familia) (r : Requerente) (autorizacaoPolicial : Bool) : Bool :=
  legitimidade l f r && autorizacaoPolicial

/-- The two readings differ exactly when there is no spouse, no adult descendant and some minor descendant. -/
theorem leituras29_diferem (f : Familia) :
    legitimidade .leituraA f .parenteMaisProximo ≠ legitimidade .leituraB f .parenteMaisProximo ↔
      (f.conjugeSobrevivo = false ∧ f.descendentesMaiores = 0 ∧ f.descendentesMenores ≠ 0) := by
  cases f with
  | mk c a m => cases c <;> by_cases ha : a = 0 <;> by_cases hm : m = 0 <;> simp [legitimidade, ha, hm]

/-- Under `leituraB`, with only minor descendants, nobody but the testamenteiro has standing. -/
theorem leituraB_so_testamenteiro (f : Familia) (h1 : f.conjugeSobrevivo = false)
    (h2 : f.descendentesMaiores = 0) (h3 : f.descendentesMenores ≠ 0) (r : Requerente)
    (hr : legitimidade .leituraB f r = true) : ∃ c, r = .testamenteiro c := by
  cases r with
  | conjuge => simp [legitimidade, h1] at hr
  | descendentes n => simp [legitimidade, h2] at hr; omega
  | parenteMaisProximo => simp [legitimidade, h1, h2, h3] at hr
  | testamenteiro c => exact ⟨c, rfl⟩

/-- A spouse excludes descendants and the nearest relative under both readings. -/
theorem conjuge_exclui (l : Leitura29) (f : Familia) (h : f.conjugeSobrevivo = true) (n : Nat) :
    legitimidade l f (.descendentes n) = false ∧ legitimidade l f .parenteMaisProximo = false := by
  simp [legitimidade, h]

/-! ## Art. 31 -/

/-- Source: Decreto 48770/1968 [anexo2] art. 31 (vigor 1900-01-01). Trasladações exempt from alvará: corpses of
persons dead less than 48 hours ago to be inhumed in a cemetery of the same concelho, and transfers of grave inside the
parish cemetery. -/
def dispensaAlvara (horasDesdeObito : Nat) (cemiterioDoConcelho transferenciaNoCemiterioParoquial : Bool) : Bool :=
  (horasDesdeObito < 48 && cemiterioDoConcelho) || transferenciaNoCemiterioParoquial

theorem dispensa31_48h (h : Nat) (hh : 48 ≤ h) : dispensaAlvara h true false = false := by
  simp [dispensaAlvara]; omega

/-! ## Art. 35 -/

/-- Facts of a concession of land for perpetual graves or jazigos. -/
structure Concessao35 where
  /-- day number (`Date.toDays`) of the choice and demarcation of the land -/
  diaEscolhaDemarcacao : Nat
  /-- day of payment of the fee, if paid -/
  diaPagamento : Option Nat
  reciboSisa : Bool
  /-- early inhumation under § 1: day of the inhumation, if any -/
  diaInumacaoAntecipada : Option Nat
  depositoPrevio : Bool
  /-- day of the request with the sisa document, if filed -/
  diaRequerimento : Option Nat
  deriving Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 35 (vigor 1900-01-01). The fee is collected within the period (blank
in the model, parameter) from the choice and demarcation, and only against the sisa receipt. -/
def pagamentoTempestivo (prazoPagamento : Nat) (c : Concessao35) : Bool :=
  match c.diaPagamento with
  | some d => c.diaEscolhaDemarcacao ≤ d && d ≤ c.diaEscolhaDemarcacao + prazoPagamento && c.reciboSisa
  | none => false

/-- Source: Decreto 48770/1968 [anexo2] art. 35 § 1 (vigor 1900-01-01). Early inhumation in a perpetual grave is
allowed only after depositing the amount of the fee; the request (with the sisa document) is due within the eight
days following the inhumation. -/
def inumacaoAntecipadaRegular (c : Concessao35) : Bool :=
  match c.diaInumacaoAntecipada, c.diaRequerimento with
  | some i, some r => c.depositoPrevio && i ≤ r && r ≤ i + 8 && c.reciboSisa
  | _, _ => false

/-- Outcome under art. 35 § 2. -/
structure Efeitos35 where
  perdaImportancias : Bool
  /-- lapse of the acts of art. 34 (deliberation, choice and demarcation) -/
  caducidadeActos34 : Bool
  /-- the early inhumation follows the regime of temporary graves -/
  regimeTemporario : Bool
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 35 § 2 (vigor 1900-01-01). Missing a deadline of the article loses the
sums paid or deposited, lapses the acts of art. 34, and an early inhumation falls under the temporary-grave regime. -/
def efeitos35 (prazoPagamento : Nat) (c : Concessao35) : Efeitos35 :=
  let antecipada := c.diaInumacaoAntecipada.isSome
  let cumpre := if antecipada then inumacaoAntecipadaRegular c else pagamentoTempestivo prazoPagamento c
  { perdaImportancias := !cumpre, caducidadeActos34 := !cumpre, regimeTemporario := antecipada && !cumpre }

/-- An early inhumation without request within eight days always falls into the temporary regime. -/
theorem antecipada35_sem_requerimento (p : Nat) (c : Concessao35) (i : Nat)
    (hi : c.diaInumacaoAntecipada = some i) (hr : ∀ r, c.diaRequerimento = some r → i + 8 < r) :
    (efeitos35 p c).regimeTemporario = true := by
  unfold efeitos35 inumacaoAntecipadaRegular
  rw [hi]
  cases h : c.diaRequerimento with
  | none => simp
  | some r => have := hr r h; simp; intros; omega

/-! ## Arts. 42 and 43 -/

/-- Facts of a jazigo for arts. 42-43. -/
structure Jazigo42 where
  concessionariosDesconhecidosOuParteIncerta : Bool
  ultimaInumacao : Date
  ultimasObras : Date
  /-- other acts of the owners or civil-law interruption of prescription after the later of the two dates -/
  interrupcaoCivil : Bool
  /-- date of the citation by edicts (two most read newspapers, usual places) -/
  citacao : Date
  /-- § 2: sign placed on the jazigo together with the citation -/
  placaColocada : Bool
  /-- date on which the concessionaires came forward, if they did -/
  reivindicacao : Option Date
  deriving Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 42 § 1 (vigor 1900-01-01). Start of the ten years: the later of the last
inhumation and the most recent conservation or improvement works. -/
def inicioPrazo42 (j : Jazigo42) : Date :=
  if j.ultimaInumacao.key ≤ j.ultimasObras.key then j.ultimasObras else j.ultimaInumacao

/-- Source: Decreto 48770/1968 [anexo2] art. 42 (vigor 1900-01-01). A jazigo is abandoned when its concessionaires are
unknown or of unknown residence, have not exercised their rights for more than ten years, and do not come forward
within sixty days after the citation by edicts, the end passed from a Sunday or holiday. -/
def abandonado (j : Jazigo42) : Bool :=
  j.concessionariosDesconhecidosOuParteIncerta && !j.interrupcaoCivil &&
    (anniv (inicioPrazo42 j) 10).key < j.citacao.key &&
    match j.reivindicacao with
    | some r => ccEnd calendario j.citacao.toDays 60 < r.toDays
    | none => true

/-- Source: Decreto 48770/1968 [anexo2] art. 43 (vigor 1900-01-01). After the sixty days of art. 42 the file, with
proof of abandonment and of the formalities (including the sign of § 2), goes to the presidente da Câmara; § único:
he declares the prescription after a deliberation of the Câmara. -/
def declaracaoPrescricaoPossivel (j : Jazigo42) (hoje : Date) (deliberacaoCamara : Bool) : Bool :=
  ccEnd calendario j.citacao.toDays 60 < hoje.toDays && abandonado j && j.placaColocada &&
    deliberacaoCamara

/-- Cited on 7 January 2026, the sixty days end on Sunday, 8 March: Monday the 9th is still theirs.
-/
example : [9, 10].map (fun d => declaracaoPrescricaoPossivel
    ⟨true, ⟨2000, 1, 1⟩, ⟨2000, 1, 1⟩, false, ⟨2026, 1, 7⟩, true, none⟩ ⟨2026, 3, d⟩ true) =
      [false, true] := by
  decide +kernel

/-- Source: Decreto 48770/1968 [anexo2] art. 54 (vigor 1900-01-01). The eight-year conservation duty is met at
date `hoje` when the last works are less than eight years old (or the Junta extended the period, § 3). -/
def conservacaoEmDia (ultimasObras hoje : Date) (prorrogacao : Option Date) : Bool :=
  !anosDecorridos ultimasObras 8 hoje ||
    match prorrogacao with
    | some p => hoje.key ≤ p.key
    | none => false

/-- Keeping the eight-year conservation cycle (without extension) at the citation date rules out abandonment. -/
theorem conservacao_impede_abandono (j : Jazigo42)
    (h : conservacaoEmDia j.ultimasObras j.citacao none = true) : abandonado j = false := by
  unfold conservacaoEmDia anosDecorridos at h
  simp at h
  rw [anniv_key] at h
  have : (anniv (inicioPrazo42 j) 10).key ≥ j.citacao.key := by
    rw [anniv_key]; unfold inicioPrazo42; split <;> omega
  unfold abandonado
  simp; intros; omega

/-- Read literally, any works restart the count: a jazigo abandoned at citation stops being so if the Junta did works
under art. 54 § 2 less than ten years before the citation. -/
theorem obrasJunta_reiniciam (j : Jazigo42) (obrasJunta : Date)
    (h : j.citacao.key ≤ (anniv obrasJunta 10).key) :
    abandonado { j with ultimasObras := obrasJunta } = false := by
  unfold abandonado inicioPrazo42
  simp only
  have : j.citacao.key ≤ (anniv (if j.ultimaInumacao.key ≤ obrasJunta.key then obrasJunta
      else j.ultimaInumacao) 10).key := by
    rw [anniv_key] at *; split <;> omega
  simp; intros; omega

/-- The prescription cannot be declared within the sixty days after the citation. -/
theorem prescricao43_apos60 (j : Jazigo42) (hoje : Date) (d : Bool)
    (h : hoje.toDays ≤ j.citacao.toDays + 60) : declaracaoPrescricaoPossivel j hoje d = false := by
  have hfim : ¬ ccEnd calendario j.citacao.toDays 60 < hoje.toDays := by
    have := roll_ge (ccOpen calendario) (j.citacao.toDays + ccEff 60)
    have h60 : ccEff 60 = 60 := by decide
    unfold ccEnd
    omega
  simp [declaracaoPrescricaoPossivel, hfim]

/-! ## Art. 52 -/

/-- Source: Decreto 48770/1968 [anexo2] art. 52 (vigor 1900-01-01). A jazigo de capela must be at least 1,50 m in
front and 2,30 m in depth (dimensions in centimetres). -/
def dimensoesCapelaValidas (frenteCm fundoCm : Nat) : Bool := 150 ≤ frenteCm && 230 ≤ fundoCm

/-! ## Art. 54 -/

/-- Situation for direct works by the Junta (art. 54 §§ 1-2). -/
structure Obras54 where
  urgencia : Bool
  /-- deadline set in the notice of § 1, as day number, if a notice was given -/
  prazoAviso : Option Nat
  obrasExecutadas : Bool
  deriving Repr

/-- Source: Decreto 48770/1968 [anexo2] art. 54 § 2 (vigor 1900-01-01). The Junta may order the works directly, at the
expense of the interested, in urgency or when the deadline of the § 1 notice was not respected. -/
def juntaPodeOrdenar (o : Obras54) (hoje : Nat) : Bool :=
  o.urgencia ||
    match o.prazoAviso with
    | some p => p < hoje && !o.obrasExecutadas
    | none => false

/-- Source: Decreto 48770/1968 [anexo2] art. 54 § 2 (vigor 1900-01-01). With several concessionaires each is jointly
and severally liable for the whole expense: the amount claimable from any one of them is the total. -/
def exigivelDeCada (despesaTotal : Cents) (_concessionario : Nat) : Cents := despesaTotal

/-- Source: Decreto 48770/1968 [anexo2] art. 54 § 4 (vigor 1900-01-01). The concessionaire may invoke the lack or
ignorance of the § 1 notice only if he indicated his current address to the Junta or the cemetery services. -/
def faltaAvisoRelevante (moradaIndicada faltaOuDesconhecimentoAviso : Bool) : Bool :=
  moradaIndicada && faltaOuDesconhecimentoAviso

/-- Without notice and without urgency the Junta cannot order the works directly. -/
theorem junta54_sem_aviso (o : Obras54) (h : Nat) (hu : o.urgencia = false) (ha : o.prazoAviso = none) :
    juntaPodeOrdenar o h = false := by
  simp [juntaPodeOrdenar, hu, ha]

end Law.Acts.Decreto_48770_1968.P014
