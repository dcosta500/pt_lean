import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Suspensos

/-!
# DL 173/1992 (batch 007): shipyard concession granted by the JAPC — bases V, X, XV to XVII, XXV to XXVIII

## Articles formalized
Formalized (9): annex bases V, X, XV, XVI, XVII, XXV, XXVI, XXVII, XXVIII. None triaged.

## Units and time
* Money is in escudos (`Escudos := Int`); 1 conto = 1000 escudos. Rates are milli-percent (`Rate`, 15 % = `15000`).
* Periods in days use `Law.Date.addDays` (day of the event not counted, last day included); periods in months
  and years use `Law.Civil.GeralObrigacoes.addMonths` / `addYears` (art. 279 c) CC).
* Positions inside the concession term (bases XVI n.os 6, 7, 9 and XVII) are counted in completed months since the
  start of the term (approval of the regulamento de exploração, base XV n.º 1). `T` is the total term in years
  (30, or 30 + 10·n after n extensions).
* The fixed dates for an act (Base XVII n.º 8 and Base XXVII) pass from a Sunday or holiday to the
  next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not
  move them. The other reading, that the named day is the last one even then, is not followed.
  Municipal holidays are not in the calendar. The periods in days, months and years are not moved.
* Judgments ("quando necessário", "consoante a gravidade", "que tiver por convenientes", "inadequado") and the facts
  of approvals or authorisations are `Bool` inputs.

## Readings chosen
* Base X n.º 3: the JAPC must decide within 30 days of presentation; the text gives no effect to silence, so works
  other than urgent small repairs may start only after an approval (no tacit approval). Noted, not a finding.
* Base XV n.º 1: "até 1 ano antes do termo" = on or before the date one year before the current end
  (`addYears start (29 + 10·n)`).
* Base XVI n.º 1 grants no indemnity, but n.º 9 expressly grants one for new installations of the last 15 years:
  special rule over general, not a conflict. N.º 3 ("novos períodos de exploração") concerns periods agreed outside
  the base XV prorrogação, which postpones the term itself (n.º 1 "ou qualquer das suas prorrogações").
* Base XVI n.º 9: "por cada ano decorrido" = completed years; the indemnity is kept exact in fifteenths of an escudo.
  The 15-year window and the 1/15 schedule meet at zero, so there is no cliff (`indemnizacaoInst_quinze`).
* Base XVII n.º 1: "decorrido metade do respectivo prazo" is applied to the notification; the effect follows at
  least two years after it. With prorrogações the "respectivo prazo" may be the original 30 years or the extended
  term: `Leitura`, `leituras_resgate_diferem`. N.º 7: "anos que faltarem" counted in completed years (floor); the
  annuity, an average of 15 % of total receipts over five years, is exactly 3 % of their sum
  (`anuidade_tres_pct`). Under the 30-year term at most 13 annuities are due (`resgate_max_anuidades_30`).
* Base XXVI n.º 2: yearly update by the inflation rate is modelled exactly (product of `100000 + r`, denominator
  `100000^years`); both limits move together, so their 2 : 5 ratio is kept (`limites_proporcionais`). The caução of
  base XXV is not indexed: at base values it equals ten maximal fines (`caucao_dez_multas_max`); this changes as the
  limits are updated. Noted, not a finding.
* Base XXVIII: the trailing "(ver documento original)" in the DB text is an artefact; the composition rule and the
  30-day replacement period are in the text and are formalized.

## Findings
None.

## Left out
Base V n.º 1 (plan of the estaleiro), base X n.os 1, 2, 7 (duty of maintenance, fund terms, removal order: judgment),
base XV n.º 2 (terms changed by additional contracts), base XVI n.os 2, 5, 8, 10 (qualitative duties; value fixed
by agreement or arbitration), base XVII n.os 2 to 5 (indemnity for desistance, assumption of obligations, labour
regime), the reference interest rate of base XVII n.º 9 (a parameter), base XXVI n.º 4.
-/

namespace Law.Acts.DL_173_1992.P007
open Law Law.Date Law.Civil.GeralObrigacoes

/-- Escudos (whole units). -/
abbrev Escudos := Int

/-- One conto = 1000 escudos. -/
def conto : Escudos := 1000

/-! ## Base V — completion of the establishment -/

/-- Source: DL 173/1992 [anexo] art. Base V n.º 2 (vigor 1900-01-01). Last day for the buildings, installations and
means of base IV: 12 months from the signing of the concession contract. -/
def prazoConclusao (assinatura : Date) : Date := addMonths assinatura 12

/-- Source: DL 173/1992 [anexo] art. Base V n.º 2 (vigor 1900-01-01). The establishment was completed in time. -/
def conclusaoTempestiva (assinatura conclusao : Date) : Bool := decide (conclusao ≤ prazoConclusao assinatura)

/-- Source: DL 173/1992 [anexo] art. Base V n.º 3 (vigor 1900-01-01). Construction of buildings and installations
and acquisition of equipment need JAPC authorisation; consulting the DGP ("quando necessário") is for the JAPC and
does not condition the authorisation. -/
def construcaoAutorizada (autorizacaoJAPC _consultaDGP : Bool) : Bool := autorizacaoJAPC

/-! ## Base X — conservation of the assets -/

/-- Kinds of works under base X. -/
inductive Obra
  | construcaoConservacaoReparacao   -- n.º 3, general rule
  | pequenaReparacaoUrgente          -- n.º 3, exception
  | substituicaoOuNovaInstalacao     -- n.º 4, via base V n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 173/1992 [anexo] art. Base X n.º 3 (vigor 1900-01-01). Works may start only after JAPC approval of
the project, except urgent small repairs. Also n.º 4: replacements and new installations follow base V n.º 3
(JAPC authorisation). -/
def podeIniciar (o : Obra) (aprovadoJAPC : Bool) : Bool :=
  match o with
  | .pequenaReparacaoUrgente => true
  | .construcaoConservacaoReparacao => aprovadoJAPC
  | .substituicaoOuNovaInstalacao => construcaoAutorizada aprovadoJAPC false

/-- Source: DL 173/1992 [anexo] art. Base X n.º 3 (vigor 1900-01-01). Last day for the JAPC to approve a project:
30 days counted from its presentation. -/
def prazoAprovacaoJAPC (apresentacao : Date) : Date := addDays apresentacao 30

/-- Source: DL 173/1992 [anexo] art. Base X n.º 3 (vigor 1900-01-01). Urgent small repairs: the JAPC must be informed
within the three days following the day the works start. -/
def comunicacaoUrgenteTempestiva (inicio comunicacao : Date) : Bool := decide (comunicacao ≤ addDays inicio 3)

/-- A replaced item or demolition product (base X n.º 5). -/
structure BemSubstituido where
  /-- an infrastructure or equipment of the State -/
  doEstado : Bool
  /-- approval of its replacement by the minister of tutelage -/
  aprovacaoMinistro : Bool

/-- Source: DL 173/1992 [anexo] art. Base X n.º 5 (vigor 1900-01-01). Demolition products and replaced equipment
belong to the concessionária and may be sold, except State infrastructures and equipment. -/
def podeAlienar (b : BemSubstituido) : Bool := !b.doEstado

/-- Source: DL 173/1992 [anexo] art. Base X n.º 5 (vigor 1900-01-01). Replacing a State infrastructure or equipment
needs the minister's approval (on top of the JAPC authorisation of n.º 4). -/
def substituicaoPermitida (b : BemSubstituido) (autorizacaoJAPC : Bool) : Bool :=
  autorizacaoJAPC && (!b.doEstado || b.aprovacaoMinistro)

/-- Source: DL 173/1992 [anexo] art. Base X n.º 6 (vigor 1900-01-01). Equipment may leave the concession area only
after prior communication to the JAPC; its return must also be reported. -/
def saidaEquipamentoRegular (comunicadaPreviamente reposicaoInformada regressou : Bool) : Bool :=
  comunicadaPreviamente && (!regressou || reposicaoInformada)

/-! ## Base XV — term of the concession -/

/-- Source: DL 173/1992 [anexo] art. Base XV n.º 1 (vigor 1900-01-01). End of the concession after `n` extensions:
30 years from the approval of the regulamento de exploração, plus 10 years per extension. -/
def termo (aprovacaoRegulamento : Date) (n : Nat) : Date := addYears aprovacaoRegulamento (30 + 10 * n)

/-- Source: DL 173/1992 [anexo] art. Base XV n.º 1 (vigor 1900-01-01). The (n+1)-th extension needs mutual
agreement of concedente and concessionária no later than one year before the current end. -/
def prorrogacaoValida (aprovacaoRegulamento : Date) (n : Nat) (acordoMutuo : Bool) (dataAcordo : Date) : Bool :=
  acordoMutuo && decide (dataAcordo ≤ addYears aprovacaoRegulamento (29 + 10 * n))

/-- Each extension pushes the end strictly later, for every start date. -/
theorem termo_strict (s : Date) (n : Nat) : termo s n < termo s (n + 1) := by
  unfold termo addYears
  exact addMonths_strict s (by omega)

/-- The agreement deadline is strictly before the current end. -/
theorem prazoAcordo_antes_termo (s : Date) (n : Nat) : addYears s (29 + 10 * n) < termo s n := by
  unfold termo addYears
  exact addMonths_strict s (by omega)

/-! ## Base XVI — end of the concession -/

/-- Source: DL 173/1992 [anexo] art. Base XVI n.º 4 (vigor 1992-08-31). Amount the JAPC may take from the renewal
fund (base X n.º 2) when the caução does not cover the restoration: the shortfall, capped by the fund. -/
def retiradaFundo (custoReposicao caucao fundo : Escudos) : Escudos :=
  min (max 0 (custoReposicao - caucao)) (max 0 fundo)

theorem retiradaFundo_zero_se_caucao_basta (c k f : Escudos) (h : c ≤ k) : retiradaFundo c k f = 0 := by
  unfold retiradaFundo; unfold Escudos at *; omega

theorem retiradaFundo_cobre (c k f : Escudos) (h : c - k ≤ f) : k + retiradaFundo c k f ≥ c := by
  unfold retiradaFundo; unfold Escudos at *; omega

/-- Source: DL 173/1992 [anexo] art. Base XVI n.º 6 (vigor 1992-08-31). Once the last year of the term has begun
(month `12T − 12`), the concessionária may terminate employment contracts only with JAPC authorisation. -/
def rescisaoPermitida (T mes : Nat) (autorizacaoJAPC : Bool) : Bool :=
  decide (mes < 12 * T - 12) || autorizacaoJAPC

/-- Source: DL 173/1992 [anexo] art. Base XVI n.º 7 (vigor 1992-08-31). The JAPC may take continuity measures,
without indemnity, in the last three years of the term. -/
def providenciasContinuidadePermitidas (T mes : Nat) : Bool := decide (12 * T - 36 ≤ mes)

/-- A new installation (base XVI n.º 9). -/
structure NovaInstalacao where
  /-- month (since the start of the term) in which it was established -/
  mesEstabelecimento : Nat
  /-- its value (fixed under n.º 10) -/
  valor : Escudos
  /-- completed years since it entered into exploration, at handover -/
  anosEmExploracao : Nat

/-- Source: DL 173/1992 [anexo] art. Base XVI n.º 9 (vigor 1992-08-31). Indemnity at handover for an installation
established in the last 15 years of the term: its value less 1/15 per completed year in exploration.
Exact, in fifteenths of an escudo. -/
def indemnizacaoInst15 (T : Nat) (i : NovaInstalacao) : Int :=
  if 12 * T - 180 ≤ i.mesEstabelecimento then i.valor * ((15 - i.anosEmExploracao : Nat) : Int) else 0

/-- Never more than the value, never negative. -/
theorem indemnizacaoInst_bounds (T : Nat) (i : NovaInstalacao) (hv : 0 ≤ i.valor) :
    0 ≤ indemnizacaoInst15 T i ∧ indemnizacaoInst15 T i ≤ 15 * i.valor := by
  unfold indemnizacaoInst15
  split
  · have h : ((15 - i.anosEmExploracao : Nat) : Int) ≤ 15 := by omega
    exact ⟨Int.mul_nonneg hv (by omega), by
      have := Int.mul_le_mul_of_nonneg_left h hv; rw [Int.mul_comm 15]; exact this⟩
  · unfold Escudos at *; omega

/-- Older installations get less (antitone in the years in exploration). -/
theorem indemnizacaoInst_antitone (T : Nat) (i : NovaInstalacao) (hv : 0 ≤ i.valor) (k : Nat) :
    indemnizacaoInst15 T { i with anosEmExploracao := i.anosEmExploracao + k } ≤ indemnizacaoInst15 T i := by
  unfold indemnizacaoInst15
  simp only
  split
  · apply Int.mul_le_mul_of_nonneg_left _ hv; omega
  · omega

/-- No cliff: after 15 years in exploration the indemnity is zero, which is also what an installation just outside
the 15-year window gets. -/
theorem indemnizacaoInst_quinze (T : Nat) (i : NovaInstalacao) (h : 15 ≤ i.anosEmExploracao) :
    indemnizacaoInst15 T i = 0 := by
  unfold indemnizacaoInst15
  have : (15 - i.anosEmExploracao : Nat) = 0 := by omega
  rw [this]; simp

/-! ## Base XVII — redemption (resgate) -/

/-- Which term "metade do respectivo prazo" refers to after extensions. -/
inductive Leitura
  | prazoInicial    -- the original 30 years
  | prazoProrrogado -- the term as extended (30 + 10·n years)
  deriving DecidableEq, Repr

/-- Term in years under a reading, after `n` extensions. -/
def prazoAnos : Leitura → Nat → Nat
  | .prazoInicial, _ => 30
  | .prazoProrrogado, n => 30 + 10 * n

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). The JAPC, with authorisation of the
Minister of the Sea, may notify the resgate once half the term (`6T` months) has elapsed. -/
def resgateNotificavel (T mesNotificacao : Nat) (autorizacaoMinistro : Bool) : Bool :=
  autorizacaoMinistro && decide (6 * T ≤ mesNotificacao)

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). The resgate takes effect only two years
(24 months) or more after the notification. -/
def resgateEfectivavel (mesNotificacao mesEfectivacao : Nat) : Bool := decide (mesNotificacao + 24 ≤ mesEfectivacao)

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 7 (vigor 1900-01-01). Years still to run at the resgate
(completed years). -/
def anosEmFalta (T mesEfectivacao : Nat) : Nat := (12 * T - mesEfectivacao) / 12

/-- Total receipts of the five years before the resgate. -/
structure Receitas5 where
  r1 : Escudos
  r2 : Escudos
  r3 : Escudos
  r4 : Escudos
  r5 : Escudos

def Receitas5.total (r : Receitas5) : Escudos := r.r1 + r.r2 + r.r3 + r.r4 + r.r5

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 7 (vigor 1900-01-01). Annuity: average over the last five years of
the net operating receipts, deemed 15 % of total receipts. In units of 10⁻⁵ escudo (milli-percent scale). -/
def anuidade (r : Receitas5) : Int := scaled r.total 15000 / 5

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 7 (vigor 1900-01-01). Redemption indemnity: one annuity per year
still to run. In units of 10⁻⁵ escudo. -/
def indemnizacaoResgate (T mesEfectivacao : Nat) (r : Receitas5) : Int :=
  (anosEmFalta T mesEfectivacao : Int) * anuidade r

/-- The annuity is exactly 3 % of the five-year receipts (no rounding arises). -/
theorem anuidade_tres_pct (r : Receitas5) : anuidade r = scaled r.total 3000 := by
  unfold anuidade scaled; omega

/-- Under a term of `T` years, a valid resgate leaves at most `6T − 24` months to run. -/
theorem resgate_meses_em_falta (T mn me : Nat) (a : Bool)
    (h1 : resgateNotificavel T mn a = true) (h2 : resgateEfectivavel mn me = true) :
    12 * T - me ≤ 6 * T - 24 := by
  simp [resgateNotificavel, resgateEfectivavel] at h1 h2
  omega

/-- Under the 30-year term, at most 13 annuities are ever due. -/
theorem resgate_max_anuidades_30 (mn me : Nat) (a : Bool)
    (h1 : resgateNotificavel 30 mn a = true) (h2 : resgateEfectivavel mn me = true) :
    anosEmFalta 30 me ≤ 13 := by
  have := resgate_meses_em_falta 30 mn me a h1 h2
  unfold anosEmFalta; omega

/-- After one extension the two readings of "metade do respectivo prazo" differ: a notification in month 200
(year 16 and a bit) is valid under the original term and premature under the extended one. -/
theorem leituras_resgate_diferem :
    resgateNotificavel (prazoAnos .prazoInicial 1) 200 true = true ∧
    resgateNotificavel (prazoAnos .prazoProrrogado 1) 200 true = false := by decide

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 6 (vigor 1900-01-01). Value of the assets acquired by the JAPC:
value at the resgate date less the amortisations that should technically have been made. -/
def valorBensResgate (valorNaData amortizacoesTecnicas : Escudos) : Escudos := valorNaData - amortizacoesTecnicas

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 8 (vigor 1900-01-01). The inventory of year `ano` is due by
31 May of that year. -/
def prazoInventario (ano : Nat) : Date := Law.Prazos.passaFim ⟨ano, 5, 31⟩

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 8 (vigor 1900-01-01). It refers to 31 December of the previous
year. -/
def referenciaInventario (ano : Nat) : Date := ⟨ano - 1, 12, 31⟩

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 9 (vigor 1900-01-01). Payment of the acquisition (n.º 5) and the
indemnity (n.º 7), at once or in annuities, must end by the original end of the term; amounts owed bear interest
at the reference rate (a parameter, milli-percent per year; result in 10⁻⁵ escudo per year). -/
def pagamentoNoLimite (ultimaPrestacao fimConcessao : Date) : Bool := decide (ultimaPrestacao ≤ fimConcessao)

/-- Source: DL 173/1992 [anexo] art. Base XVII n.º 9 (vigor 1900-01-01). Yearly interest on the amount owed. -/
def jurosAnuais (emDebito : Escudos) (taxaReferencia : Rate) : Int := scaled emDebito taxaReferencia

/-! ## Base XXV — caução -/

/-- Source: DL 173/1992 [anexo] art. Base XXV n.º 1 (vigor 1900-01-01). Amount of the caução: 5000 contos. -/
def caucao : Escudos := 5000 * conto

/-- Source: DL 173/1992 [anexo] art. Base XXV n.º 1 (vigor 1900-01-01). Deposit due within 30 days of signing. -/
def prazoDepositoCaucao (assinatura : Date) : Date := addDays assinatura 30

/-- Source: DL 173/1992 [anexo] art. Base XXV n.º 2 (vigor 1900-01-01). Reconstitution within 20 days of the JAPC
notice, whenever any amount was drawn. -/
def prazoReconstituicao (aviso : Date) : Date := addDays aviso 20

/-- Forms of the caução. -/
inductive FormaCaucao
  | deposito | titulosDividaPublica | garantiaBancaria | seguroCaucao
  deriving DecidableEq, Repr

/-- Source: DL 173/1992 [anexo] art. Base XXV n.º 3 (vigor 1900-01-01). The deposit may be replaced by public debt
securities, a bank guarantee or a surety insurance, if accepted under the law. -/
def formaAdmissivel (f : FormaCaucao) (aceiteNosTermosLegais : Bool) : Bool :=
  match f with
  | .deposito => true
  | _ => aceiteNosTermosLegais

/-! ## Base XXVI — contractual fines -/

/-- Source: DL 173/1992 [anexo] art. Base XXVI n.º 1 (vigor 1900-01-01). Base minimum fine: 200 contos. -/
def multaMin : Escudos := 200 * conto

/-- Source: DL 173/1992 [anexo] art. Base XXVI n.º 1 (vigor 1900-01-01). Base maximum fine: 500 contos. -/
def multaMax : Escudos := 500 * conto

/-- Product of `100000 + r` over the yearly inflation rates (milli-percent). -/
def fatorInflacao (taxas : List Rate) : Int := taxas.foldl (fun acc r => acc * (100000 + r)) 1

/-- Denominator `100000 ^ (number of updates)`. -/
def denominador (taxas : List Rate) : Int := (100000 : Int) ^ taxas.length

/-- Source: DL 173/1992 [anexo] art. Base XXVI n.º 2 (vigor 1900-01-01). Limits updated each 1 January by the
inflation rate; exact, scaled by `denominador taxas`. -/
def limiteActualizado (base : Escudos) (taxas : List Rate) : Int := base * fatorInflacao taxas

/-- Source: DL 173/1992 [anexo] art. Base XXVI n.º 1 (vigor 1900-01-01). A fine is lawful if no more serious sanction
applies and the amount lies within the (updated) limits; the amount within the range is the JAPC's judgment of
gravity and frequency. -/
def multaValida (sancaoMaisGrave : Bool) (valor : Escudos) (taxas : List Rate) : Bool :=
  !sancaoMaisGrave &&
    decide (limiteActualizado multaMin taxas ≤ valor * denominador taxas) &&
    decide (valor * denominador taxas ≤ limiteActualizado multaMax taxas)

/-- Source: DL 173/1992 [anexo] art. Base XXVI n.º 3 (vigor 1900-01-01). A fine not paid voluntarily within 30 days
of notification is drawn from the caução. -/
def levantarDaCaucao (notificacao : Date) (pagamento : Option Date) : Bool :=
  match pagamento with
  | some p => !decide (p ≤ addDays notificacao 30)
  | none => true

/-- The update keeps the 2 : 5 ratio between the limits, whatever the inflation path. -/
theorem limites_proporcionais (taxas : List Rate) :
    5 * limiteActualizado multaMin taxas = 2 * limiteActualizado multaMax taxas := by
  unfold limiteActualizado multaMin multaMax conto
  omega

/-- At base values the caução equals ten maximal fines. -/
theorem caucao_dez_multas_max : caucao = 10 * multaMax := by decide

/-- With no update, the range is valid only within 200 to 500 contos. -/
theorem multa_base_limites (v : Escudos) :
    multaValida false v [] = true ↔ 200000 ≤ v ∧ v ≤ 500000 := by
  simp [multaValida, limiteActualizado, fatorInflacao, denominador, multaMin, multaMax, conto]

/-! ## Base XXVII — statistics -/

/-- Source: DL 173/1992 [anexo] art. Base XXVII (vigor 1900-01-01). Statistics and accounting data for month `mes`
of `ano` are due by the 15th of the following month. -/
def prazoEstatisticas (ano mes : Nat) : Date :=
  Law.Prazos.passaFim (addMonths ⟨ano, mes, 15⟩ 1)

/-- 15 January 2025 is a Wednesday; 15 November 2026 and 31 May 2026 are Sundays. -/
example : prazoEstatisticas 2024 12 = ⟨2025, 1, 15⟩ ∧
    prazoEstatisticas 2026 10 = ⟨2026, 11, 16⟩ ∧ prazoInventario 2026 = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-! ## Base XXVIII — arbitral tribunal -/

/-- Who appoints an arbitrator. -/
inductive Nomeante
  | japc | concessionaria | acordoPartes | juizComarca
  deriving DecidableEq, Repr

/-- Source: DL 173/1992 [anexo] art. Base XXVIII n.º 1 (vigor 1900-01-01). Three arbitrators: one by the JAPC, one by
the concessionária, the presiding one by agreement or, failing it, by the judge of the comarca of the concedente's
seat. -/
def nomeantes (acordoPresidente : Bool) : List Nomeante :=
  [.japc, .concessionaria, if acordoPresidente then .acordoPartes else .juizComarca]

/-- Source: DL 173/1992 [anexo] art. Base XXVIII n.º 2 (vigor 1900-01-01). Party arbitrators must be appointed before
the concessionária starts providing services. -/
def nomeacaoInicialTempestiva (nomeacao inicioServicos : Date) : Bool := decide (nomeacao < inicioServicos)

/-- Source: DL 173/1992 [anexo] art. Base XXVIII n.º 2 (vigor 1900-01-01). A vacancy must be filled within 30 days. -/
def substituicaoTempestiva (vagatura nomeacao : Date) : Bool := decide (nomeacao ≤ addDays vagatura 30)

theorem tres_arbitros (b : Bool) : (nomeantes b).length = 3 := by cases b <;> rfl

end Law.Acts.DL_173_1992.P007
