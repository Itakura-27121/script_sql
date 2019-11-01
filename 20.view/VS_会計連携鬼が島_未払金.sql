if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_会計連携鬼が島_未払金]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_会計連携鬼が島_未払金]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** オブジェクト   : ビュー [VS_会計連携鬼が島_未払金]
--****** 更新履歴       : Rev 15.7.3 新規作成 by 鈴木
--**************************************************************


CREATE    VIEW [dbo].[VS_会計連携鬼が島_未払金]

AS

SELECT HF.企業CD
     , HF.企業伝票番号
     , HF.店舗CD
     , M_店舗詳細.自社管理店舗CD
     , HF.仕入先CD
     , HF.精算仕入日
     , HF.科目CD
     , HF.伝票外税消費税金額
     , HF.伝票合計金額
     , MF.行番号
     , MF.企業食材CD
     , MF.仕入数量
     , MF.仕入単価
     , MF.仕入金額
	 , M_企業仕入先.自社仕入先CD
  FROM VS_会計連携仕入データ HF
  LEFT JOIN
       VS_会計連携仕入明細データ MF
    ON HF.企業CD = MF.企業CD
   AND HF.企業伝票番号 = MF.企業伝票番号
  LEFT JOIN
       M_店舗詳細
    ON M_店舗詳細.企業CD = HF.企業CD
   AND M_店舗詳細.店舗CD = HF.店舗CD
  LEFT JOIN
	   M_企業仕入先
	ON M_企業仕入先.企業CD = HF.企業CD
   AND M_企業仕入先.仕入先CD = HF.仕入先CD
 WHERE MF.仕入金額 <> 0 

GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

