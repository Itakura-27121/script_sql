IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VS_売上伝票_返品ﾏｲﾅｽ_自社管理コード]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VS_売上伝票_返品ﾏｲﾅｽ_自社管理コード]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW VS_売上伝票_返品ﾏｲﾅｽ_自社管理コード
AS
/************************************************************************
 *  オブジェクト: [VS_売上伝票_返品ﾏｲﾅｽ_自社管理コード]
 *  備考        : 
 *  更新履歴    : Rev 24.3.14  V2A9-470 仕入先自社管理コードの項目追加（s-1198）新規作成 by 鶴丸
 ************************************************************************/

SELECT 
    S_売上伝票HF.企業CD,
    M_企業.企業略称, 
    S_売上伝票HF.企業伝票番号,
    S_売上伝票HF.元企業伝票番号,
    S_売上伝票HF.仕入先企業伝票番号,
    S_売上伝票HF.店舗CD,
    M_店舗.店舗名称,
    S_売上伝票HF.部門CD,
    M_部門.部門名称, 
	IsNull(自社管理_部門単位.自社管理CD, IsNull(自社管理_店舗単位.自社管理CD, 自社管理_企業単位.自社管理CD)) 自社管理コード,
    S_売上伝票HF.仕入先CD, 
    S_売上伝票HF.仕入先営業所CD 営業所CD, 
    M_仕入先営業所.営業所名称, 
    S_売上伝票HF.科目CD, 
    M_科目.科目名称, 
    S_売上伝票HF.発注日, 
    S_売上伝票HF.出荷日,
    S_売上伝票HF.売上日,
    S_売上伝票HF.返品元年月,
    S_売上伝票HF.検品区分,
    S_売上伝票HF.伝票区分,
    S_売上伝票HF.支払区分,
    S_売上伝票HF.旧税率ﾌﾗｸﾞ,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票合計金額 * -1 ELSE S_売上伝票HF.店舗伝票合計金額 END END AS 店舗伝票合計金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税対象金額 * -1 ELSE S_売上伝票HF.店舗伝票外税対象金額 END END AS 店舗伝票外税対象金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税対象金額_標準税率対象 * -1 ELSE S_売上伝票HF.店舗伝票外税対象金額_標準税率対象 END END AS 店舗伝票外税対象金額_標準税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税対象金額_軽減税率対象 * -1 ELSE S_売上伝票HF.店舗伝票外税対象金額_軽減税率対象 END END AS 店舗伝票外税対象金額_軽減税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税消費税金額 * -1 ELSE S_売上伝票HF.店舗伝票外税消費税金額 END END AS 店舗伝票外税消費税金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税消費税金額_標準税率対象 * -1 ELSE S_売上伝票HF.店舗伝票外税消費税金額_標準税率対象 END END AS 店舗伝票外税消費税金額_標準税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.店舗伝票外税消費税金額_軽減税率対象 * -1 ELSE S_売上伝票HF.店舗伝票外税消費税金額_軽減税率対象 END END AS 店舗伝票外税消費税金額_軽減税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額 END END AS 店舗伝票内税対象金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象 END END AS 店舗伝票内税対象金額_標準税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象 END END AS 店舗伝票内税対象金額_軽減税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額 END END AS 店舗伝票内税消費税金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額_標準税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額_標準税率対象 END END AS 店舗伝票内税消費税金額_標準税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額_軽減税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票内税消費税金額_軽減税率対象 END END AS 店舗伝票内税消費税金額_軽減税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.店舗伝票非課税対象金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.店舗伝票非課税対象金額 END END AS 店舗伝票非課税対象金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.店舗伝票合計金額 + S_売上伝票HF.店舗伝票外税消費税金額) * -1 ELSE S_売上伝票HF.店舗伝票合計金額 + S_売上伝票HF.店舗伝票外税消費税金額 END END AS 店舗伝票税込合計金額,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.店舗伝票外税対象金額_標準税率対象 + S_売上伝票HF.店舗伝票外税消費税金額_標準税率対象 + S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象) * -1 ELSE S_売上伝票HF.店舗伝票外税対象金額_標準税率対象 + S_売上伝票HF.店舗伝票外税消費税金額_標準税率対象 + S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象 END END AS 店舗伝票税込合計金額_標準税率対象,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.店舗伝票外税対象金額_軽減税率対象 + S_売上伝票HF.店舗伝票外税消費税金額_軽減税率対象 + S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象) * -1 ELSE S_売上伝票HF.店舗伝票外税対象金額_軽減税率対象 + S_売上伝票HF.店舗伝票外税消費税金額_軽減税率対象 + S_売上伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象 END END AS 店舗伝票税込合計金額_軽減税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票合計金額 * -1 ELSE S_売上伝票HF.伝票合計金額 END 伝票合計金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税対象金額 * -1 ELSE S_売上伝票HF.伝票外税対象金額 END 伝票外税対象金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税対象金額_標準税率対象 * -1 ELSE S_売上伝票HF.伝票外税対象金額_標準税率対象 END 伝票外税対象金額_標準税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税対象金額_軽減税率対象 * -1 ELSE S_売上伝票HF.伝票外税対象金額_軽減税率対象 END 伝票外税対象金額_軽減税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税消費税金額 * -1 ELSE S_売上伝票HF.伝票外税消費税金額 END 伝票外税消費税金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税消費税金額_標準税率対象 * -1 ELSE S_売上伝票HF.伝票外税消費税金額_標準税率対象 END 伝票外税消費税金額_標準税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票HF.伝票外税消費税金額_軽減税率対象 * -1 ELSE S_売上伝票HF.伝票外税消費税金額_軽減税率対象 END 伝票外税消費税金額_軽減税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税対象金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税対象金額 END 伝票内税対象金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 END 伝票内税対象金額_標準税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 END 伝票内税対象金額_軽減税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税消費税金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税消費税金額 END 伝票内税消費税金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象 END 伝票内税消費税金額_標準税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象 END 伝票内税消費税金額_軽減税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票ｻﾌﾞHF.伝票非課税対象金額 * -1 ELSE S_売上伝票ｻﾌﾞHF.伝票非課税対象金額 END 伝票非課税対象金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.伝票合計金額 + S_売上伝票HF.伝票外税消費税金額) * -1 ELSE S_売上伝票HF.伝票合計金額 + S_売上伝票HF.伝票外税消費税金額 END 伝票税込合計金額,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.伝票外税対象金額_標準税率対象 + S_売上伝票HF.伝票外税消費税金額_標準税率対象 + S_売上伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象) * -1 ELSE S_売上伝票HF.伝票外税対象金額_標準税率対象 + S_売上伝票HF.伝票外税消費税金額_標準税率対象 + S_売上伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 END 伝票税込合計金額_標準税率対象,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN (S_売上伝票HF.伝票外税対象金額_軽減税率対象 + S_売上伝票HF.伝票外税消費税金額_軽減税率対象 + S_売上伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象) * -1 ELSE S_売上伝票HF.伝票外税対象金額_軽減税率対象 + S_売上伝票HF.伝票外税消費税金額_軽減税率対象 + S_売上伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 END 伝票税込合計金額_軽減税率対象,
    S_売上伝票HF.確定日時,
    S_売上伝票HF.伝票発行区分,
    S_売上伝票MF.行番号,
    S_売上伝票MF.企業食材CD,
    S_売上伝票MF.業者食材CD,
    M_業者企業食材.業者食材名称, 
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票MF.発注数量 * -1 ELSE S_売上伝票MF.発注数量 END 発注数量,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票MF.出荷数量 * -1 ELSE S_売上伝票MF.出荷数量 END 出荷数量,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票MF.売上数量 * -1 ELSE S_売上伝票MF.売上数量 END 売上数量,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE S_売上伝票MF.店舗売上単価 END AS 店舗売上単価,
    CASE WHEN M_企業仕入先.店舗仕入単価設定区分 = 1 THEN NULL ELSE CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票MF.店舗売上金額 * -1 ELSE S_売上伝票MF.店舗売上金額 END END AS 店舗売上金額,
    S_売上伝票MF.売上単価,
    CASE WHEN S_売上伝票HF.伝票区分 = 1 THEN S_売上伝票MF.売上金額 * -1 ELSE S_売上伝票MF.売上金額 END 売上金額,
    S_売上伝票MF.消費税区分,
    S_売上伝票MF.消費税率区分,
    S_伝票明細備考.明細備考 AS 出荷明細備考
FROM (((((((((S_売上伝票HF LEFT JOIN S_売上伝票MF
ON  S_売上伝票HF.企業CD=S_売上伝票MF.企業CD 
AND S_売上伝票HF.企業伝票番号=S_売上伝票MF.企業伝票番号)
LEFT JOIN S_売上伝票ｻﾌﾞHF ON S_売上伝票HF.企業CD = S_売上伝票ｻﾌﾞHF.企業CD 
    AND   S_売上伝票HF.企業伝票番号 = S_売上伝票ｻﾌﾞHF.企業伝票番号)
LEFT JOIN S_伝票明細備考 ON S_売上伝票MF.企業CD = S_伝票明細備考.企業CD 
    AND   S_売上伝票MF.企業伝票番号 = S_伝票明細備考.企業伝票番号
    AND   S_売上伝票MF.行番号 = S_伝票明細備考.行番号)
LEFT JOIN M_店舗 ON S_売上伝票HF.企業CD = M_店舗.企業CD 
    AND   S_売上伝票HF.店舗CD = M_店舗.店舗CD)
LEFT JOIN M_部門 ON S_売上伝票HF.企業CD = M_部門.企業CD 
    AND   S_売上伝票HF.店舗CD = M_部門.店舗CD
    AND   S_売上伝票HF.部門CD = M_部門.部門CD)
LEFT JOIN M_企業 ON S_売上伝票HF.企業CD = M_企業.企業CD)
LEFT JOIN M_仕入先営業所 ON S_売上伝票HF.仕入先CD = M_仕入先営業所.仕入先CD 
    AND   S_売上伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD)
LEFT JOIN M_科目 ON S_売上伝票HF.企業CD = M_科目.企業CD 
    AND   S_売上伝票HF.科目CD = M_科目.科目CD)
LEFT JOIN M_企業食材 ON S_売上伝票MF.企業CD= M_企業食材.企業CD 
    AND   S_売上伝票MF.企業CD = M_企業食材.企業CD
    AND   S_売上伝票MF.企業食材CD = M_企業食材.企業食材CD
LEFT JOIN M_食材店舗単価 ON S_売上伝票MF.企業CD = M_食材店舗単価.企業CD
    AND   S_売上伝票MF.企業食材CD = M_食材店舗単価.企業食材CD
    AND   S_売上伝票HF.店舗CD = M_食材店舗単価.店舗CD
LEFT JOIN M_食材地区単価 ON S_売上伝票MF.企業CD = M_食材地区単価.企業CD
    AND   S_売上伝票MF.企業食材CD = M_食材地区単価.企業食材CD
    AND   M_店舗.地区CD = M_食材地区単価.地区CD
LEFT JOIN M_業者企業食材 ON 
    CASE WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN
        CASE WHEN S_売上伝票HF.売上日 <= M_食材店舗単価.新仕入先開始日 THEN
            M_食材店舗単価.旧食材ID ELSE M_食材店舗単価.新食材ID END
    ELSE
        CASE WHEN M_食材地区単価.新仕入先開始日 IS NOT NULL THEN
            CASE WHEN S_売上伝票HF.売上日 <= M_食材地区単価.新仕入先開始日 THEN
                M_食材地区単価.旧食材ID ELSE M_食材地区単価.新食材ID END
        ELSE
            CASE WHEN S_売上伝票HF.売上日 <= M_企業食材.新仕入先開始日 THEN
                M_企業食材.旧食材ID ELSE M_企業食材.新食材ID END END END = M_業者企業食材.食材ID
    AND   S_売上伝票HF.仕入先CD=M_業者企業食材.業者CD)
LEFT JOIN M_企業仕入先 ON S_売上伝票HF.企業CD = M_企業仕入先.企業CD
    AND   S_売上伝票HF.仕入先CD = M_企業仕入先.仕入先CD
LEFT JOIN M_仕入先自社管理コード 自社管理_企業単位 ON S_売上伝票HF.企業CD = 自社管理_企業単位.企業CD
    AND 自社管理_企業単位.店舗CD = 0
    AND 自社管理_企業単位.部門CD = 0
LEFT JOIN M_仕入先自社管理コード 自社管理_店舗単位 ON S_売上伝票HF.企業CD = 自社管理_店舗単位.企業CD
    AND S_売上伝票HF.店舗CD = 自社管理_店舗単位.店舗CD
    AND 自社管理_店舗単位.部門CD = 0
LEFT JOIN M_仕入先自社管理コード 自社管理_部門単位 ON S_売上伝票HF.企業CD = 自社管理_部門単位.企業CD
    AND S_売上伝票HF.店舗CD = 自社管理_部門単位.店舗CD
    AND S_売上伝票HF.部門CD = 自社管理_部門単位.部門CD


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

