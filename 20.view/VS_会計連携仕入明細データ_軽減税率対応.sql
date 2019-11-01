--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携仕入明細データ_軽減税率対応]
--****** 更新履歴     : Rev 19.9.3   新規作成 No.18_015 軽減税率対応(s-57) by 岩武
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携仕入明細データ_軽減税率対応') and sysstat & 0xf = 2)
	drop view VS_会計連携仕入明細データ_軽減税率対応
GO

CREATE VIEW VS_会計連携仕入明細データ_軽減税率対応

AS

SELECT S_仕入伝票HF.企業CD
     , M_企業.企業名称
     , M_店舗.FCｵｰﾅｰ企業CD FC企業CD
     , S_仕入伝票HF.店舗CD
     , M_店舗.店舗名称
     , M_店舗.地区CD
     , M_地区.地区名称
     , M_店舗.業態CD
     , M_業態.業態名称
     , S_仕入伝票HF.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , S_仕入伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), S_仕入伝票HF.仕入先CD) AS 自社仕入先CD
     , M_企業仕入先.消費税区分
     , M_企業仕入先.消費税計算区分
     , S_仕入伝票HF.仕入先営業所CD
     , IsNull(M_仕入先営業所.営業所名称, '') AS 営業所名称
     , S_仕入伝票HF.科目CD
     , M_科目.科目名称
     , S_仕入伝票HF.発注日
     , S_仕入伝票HF.仕入日
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
     , S_仕入伝票HF.備考
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票MF.行番号
	 , M_企業食材.大分類CD
	 , M_大分類.大分類名称
     , S_仕入伝票MF.企業食材CD
     , IsNull(M_企業食材.企業食材名称, '') AS 企業食材名称
     , S_仕入伝票MF.業者食材CD
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.仕入数量
            ELSE S_仕入伝票MF.仕入数量 * -1
        END AS 仕入数量
     , S_仕入伝票MF.仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.仕入金額
            ELSE S_仕入伝票MF.仕入金額 * -1
        END AS 仕入金額
     , S_仕入伝票MF.店舗仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.店舗仕入金額
            ELSE S_仕入伝票MF.店舗仕入金額 * -1
        END AS 店舗仕入金額
     , S_仕入伝票MF.消費税区分 AS 明細消費税区分
     , S_仕入伝票MF.消費税率区分
     , S_仕入伝票MF.税抜単価 AS 仕入税抜単価
     , S_仕入伝票MF.店舗税抜単価 AS 店舗仕入税抜単価
     , S_仕入伝票MF.単価消費税 AS 仕入単価消費税
     , S_仕入伝票MF.店舗単価消費税 AS 店舗仕入単価消費税
  FROM S_仕入伝票HF
  LEFT JOIN
       S_仕入伝票MF
    ON S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
   AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号
  LEFT JOIN
       M_企業
    ON S_仕入伝票HF.企業CD = M_企業.企業CD
  LEFT JOIN
       M_店舗
    ON S_仕入伝票HF.企業CD = M_店舗.企業CD
   AND S_仕入伝票HF.店舗CD = M_店舗.店舗CD
  LEFT JOIN
       M_部門
    ON S_仕入伝票HF.企業CD = M_部門.企業CD
   AND S_仕入伝票HF.店舗CD = M_部門.店舗CD
   AND S_仕入伝票HF.部門CD = M_部門.部門CD
  LEFT JOIN
       M_地区
    ON M_店舗.企業CD = M_地区.企業CD
   AND M_店舗.地区CD = M_地区.地区CD
  LEFT JOIN
       M_業態
    ON M_店舗.企業CD = M_業態.企業CD
   AND M_店舗.業態CD = M_業態.業態CD
  LEFT JOIN
       M_企業仕入先
    ON S_仕入伝票HF.企業CD = M_企業仕入先.企業CD
   AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD
  LEFT JOIN
       M_仕入先営業所
    ON S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD
   AND S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD
  LEFT JOIN
       M_科目
    ON S_仕入伝票HF.企業CD = M_科目.企業CD
   AND S_仕入伝票HF.科目CD = M_科目.科目CD
  LEFT JOIN
       M_企業食材
    ON S_仕入伝票MF.企業CD = M_企業食材.企業CD
   AND S_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD
  LEFT JOIN
       M_大分類 
    ON M_企業食材.企業CD = M_大分類.企業CD 
   AND M_企業食材.大分類CD = M_大分類.大分類CD
  LEFT JOIN M_ｺﾝﾄﾛｰﾙ ON ID=1
 WHERE S_仕入伝票HF.精算仕入日 >= LEFT(DBO.FN_GETGETSUDOHANNI2(LEFT(M_ｺﾝﾄﾛｰﾙ.軽減税率開始日, 7), M_企業仕入先.締日, 1), 10)

GO

