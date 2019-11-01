if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_受注確定照会_明細]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_受注確定照会_明細]
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: PJ_受注確定照会_明細					 
//  版数		: 001								 
//  機能概要		: 受注確定照会のデータを作成			 
//  引数		: @intGyousyaCd 業者コード	@intEigyosyoCd 営業所コード					 
//  戻り値		: なし							 
//  備考		:								 
//  更新履歴　	: 2002/12/25 Rev 1.2.0 項目の取得方法変更 by 山村
//  更新履歴　	: 2004/04/06 Rev 4.4.6 新規伝票を非表示 by 山村
//  更新履歴　	: 2004/06/25 Rev 4.6.25 部門CD・名称追加対応 by toho大森
//  更新履歴　	: 2005/11/22 Rev 5.11.22 新仕入先設定時の発注単位JOIN部バグ修正 by 山村
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/


CREATE    PROCEDURE PJ_受注確定照会_明細

		@SessionId varchar(20),
        @MakeDay varchar(19),
		@lngKigyoCd numeric(8,0),
        @intSelectKigyoCd numeric(8,0),
		@intTenpo varchar(8000),
        @strHattyubi varchar(10),
		@intJyoken int
AS

DECLARE @apSql		varchar(5000)		/* SQL */

	SET @apSql = " INSERT INTO WJ_受注確定照会 SELECT"+"'" + @SessionId + "'" +" AS SESSIONID," +
				 "'" + @MakeDay + "'" + " AS 作成日時"+
				 ",S_入出荷予定伝票HF.企業伝票番号, S_入出荷予定伝票MF.行番号,S_入出荷予定伝票HF.店舗CD" +
				 ",店舗名称, S_入出荷予定伝票HF.発注日" +
				 ",S_入出荷予定伝票HF.仕入日, S_入出荷予定伝票MF.業者食材CD" +
				 ",CASE WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 THEN 業者食材名称 ELSE 新業者食材名称 END AS 業者食材名称" +
				 ",CASE WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 THEN 規格 ELSE 新規格 END AS 規格" +
				 ",CASE WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 THEN 発注入数 ELSE 新発注入数 END AS 発注入数" +
				 ",S_入出荷予定伝票MF.発注数量" +
				 ",CASE WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 THEN W_発注単位.単位名称 ELSE W_新発注単位.単位名称 END AS 単位名称" +
				 ",CASE WHEN S_入出荷予定伝票HF.部門CD = 0 OR S_入出荷予定伝票HF.部門CD IS NULL THEN NULL ELSE S_入出荷予定伝票HF.部門CD END AS 部門CD" +
				 ",M_部門.部門名称" +
				 " FROM S_入出荷予定伝票HF" +
				 " LEFT JOIN S_入出荷予定伝票MF" +
				 " ON S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号" +
				 " AND S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票MF.企業CD" +
				 " LEFT JOIN VM_企業店舗食材" +
				 " ON S_入出荷予定伝票HF.企業CD = VM_企業店舗食材.企業CD" +
				 " AND S_入出荷予定伝票HF.店舗CD = VM_企業店舗食材.店舗CD" +
				 " AND S_入出荷予定伝票MF.企業食材CD = VM_企業店舗食材.企業食材CD" +
				 " LEFT JOIN M_単位 W_発注単位" +
				 " ON VM_企業店舗食材.発注単位 = W_発注単位.単位CD" +
				 " LEFT JOIN M_単位 W_新発注単位" +
				 " ON VM_企業店舗食材.新発注単位 = W_新発注単位.単位CD" +
				 " LEFT JOIN M_部門" +
				 " ON S_入出荷予定伝票HF.企業CD = M_部門.企業CD" +
				 " AND S_入出荷予定伝票HF.店舗CD = M_部門.店舗CD" +
				 " AND S_入出荷予定伝票HF.部門CD = M_部門.部門CD" +
				 " WHERE" + 
				 " S_入出荷予定伝票HF.仕入先CD =" + CONVERT(varchar,@lngKigyoCd) +
				 " AND S_入出荷予定伝票HF.企業CD =" + CONVERT(varchar,@intSelectKigyoCd) +
				 " AND S_入出荷予定伝票HF.店舗CD IN ( " + @intTenpo + ")"

if @intJyoken = 0
	SET @apSql = @apSql + " AND S_入出荷予定伝票HF.発注日 ='" + @strHattyubi + "'" 
ELSE
	SET @apSql = @apSql + " AND S_入出荷予定伝票HF.仕入日 ='" + @strHattyubi + "'" 
	SET @apSql = @apSql + " AND S_入出荷予定伝票HF.発注日 <> ''" 


	EXEC(@apSql)



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

