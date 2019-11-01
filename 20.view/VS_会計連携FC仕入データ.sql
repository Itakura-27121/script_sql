--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携FC仕入データ]
--****** 更新履歴 　　: Rev 11.11.10 新規作成 鈴木
--****** 更新履歴     : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携FC仕入データ') and sysstat & 0xf = 2)
	drop view VS_会計連携FC仕入データ
GO

CREATE VIEW VS_会計連携FC仕入データ

AS

SELECT S_仕入伝票HF.企業CD
     , S_仕入伝票HF.企業伝票番号
     , M_店舗.FCｵｰﾅｰ企業CD FC企業CD
     , M_企業.企業略称
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), S_仕入伝票HF.仕入先CD) AS 自社仕入先CD
     , M_企業仕入先.消費税区分
     , M_企業仕入先.消費税計算区分
     , S_仕入伝票HF.科目CD
     , M_科目.科目名称
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票HF.店舗伝票合計金額
            ELSE S_仕入伝票HF.店舗伝票合計金額 * -1
        END AS 伝票合計金額
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票HF.店舗伝票外税対象金額
            ELSE S_仕入伝票HF.店舗伝票外税対象金額 * -1
        END AS 伝票外税対象金額
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票HF.店舗伝票外税消費税金額
            ELSE S_仕入伝票HF.店舗伝票外税消費税金額 * -1
        END AS 伝票外税消費税金額
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN (S_仕入伝票HF.店舗伝票合計金額 + S_仕入伝票HF.店舗伝票外税消費税金額)
            ELSE (S_仕入伝票HF.店舗伝票合計金額 + S_仕入伝票HF.店舗伝票外税消費税金額) * -1
        END AS 伝票税込金額
  FROM S_仕入伝票HF
  LEFT JOIN
       M_企業
    ON S_仕入伝票HF.企業CD = M_企業.企業CD
  LEFT JOIN
       M_店舗
    ON S_仕入伝票HF.企業CD = M_店舗.企業CD
   AND S_仕入伝票HF.店舗CD = M_店舗.店舗CD
  LEFT JOIN
       M_企業仕入先
    ON S_仕入伝票HF.企業CD = M_企業仕入先.企業CD
   AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD
  LEFT JOIN
       M_科目
    ON S_仕入伝票HF.企業CD = M_科目.企業CD
   AND S_仕入伝票HF.科目CD = M_科目.科目CD

GO

