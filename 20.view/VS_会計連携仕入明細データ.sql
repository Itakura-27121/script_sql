--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携仕入明細データ]
--****** 更新履歴     : Rev 11.12.1  新規作成 鈴木
--******              : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--******              : Rev 12.5.23  数量項目、単価項目のマイナス制御を修正 吉村
--******              : Rev 17.6.19  No.17_003 会計連携ダウンロードの項目追加　項目「大分類CD」「大分類名称」追加 by 力久
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携仕入明細データ') and sysstat & 0xf = 2)
	drop view VS_会計連携仕入明細データ
GO

CREATE VIEW VS_会計連携仕入明細データ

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


GO

