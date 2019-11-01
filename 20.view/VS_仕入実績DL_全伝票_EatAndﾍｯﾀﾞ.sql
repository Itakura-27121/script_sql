if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_仕入実績DL_全伝票_EatAndﾍｯﾀﾞ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_仕入実績DL_全伝票_EatAndﾍｯﾀﾞ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** オブジェクト   : ビュー [toho].[VS_仕入実績DL_全伝票_EatAndﾍｯﾀﾞ]
--****** 更新履歴       : Rev 15.2.10 新規作成 by 鈴木
--****** 備考           : [VS_仕入実績DL_全伝票_EatAnd]のうち、どの項目がヘッダ項目かの判定に利用
--**************************************************************
CREATE VIEW [dbo].[VS_仕入実績DL_全伝票_EatAndﾍｯﾀﾞ] 

AS 

SELECT 企業CD
     , 企業名称
     , 地区CD
     , 地区名称
     , 業態CD
     , 業態名称
     , 店舗CD
     , 店舗名称
     , 部門CD
     , 部門名称
     , 仕入先CD
     , 自社仕入先CD
     , 仕入先略称
     , 自社仕入先略称
     , 仕入先営業所CD
     , 仕入先営業所名称
     , 科目CD
     , 科目名称
     , 企業伝票番号
     , 元企業伝票番号
     , 伝票区分
     , 発注日
     , 仕入日
     , 精算仕入日
     , 納品先CD
     , 納品先名称
     , 納品先住所
     , 店舗伝票外税対象金額
     , 伝票外税対象金額
     , 店舗伝票外税消費税金額
     , 伝票外税消費税金額
     , 配送ﾊﾟﾀｰﾝCD
     , 配送ﾊﾟﾀｰﾝ名称
     , 出荷確定ﾌﾗｸﾞ
  FROM dbo.VS_仕入実績DL_全伝票_EatAnd

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

