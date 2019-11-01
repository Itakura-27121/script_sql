if exists (select * from dbo.sysobjects where id = object_id(N'[PW_NECI単位取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PW_NECI単位取得
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PW_NECI単位取得
     @intKigyoCd int          /* 企業コード */
	,@vcrKikanFr varchar(19)  /* 期間Fr */
	,@vcrKikanTo varchar(19)  /* 期間To */
    ,@intGetsujiKbn int       /* 月次区分 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : PW_NECI単位取得
//  版数　　 : 001
//  機能概要 : NEC-Iデータ連携　M_単位抽出
//  引数　　 : @intKigyoCd 		int          :企業CD
//  　　　　 : @vcrKikanFr  	varchar(19)  :期間Fr
//  　　　　 : @vcrKikanTo 		varchar(19)  :期間To
//  　　　　 : @intGetsujiKbn	int          :月次区分（使用してません）
//  備考　　 :
//  更新履歴 : 2008/08/20 新規作成 by 大庭
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/* SELECT文発行 */

SELECT @intKigyoCd as 企業CD
	  ,単位CD
      ,単位名称
      ,単位ｶﾅ名称
      ,'********' as ﾕｰｻﾞID
      ,更新日付
  FROM M_単位
  WHERE 更新日付 >= @vcrKikanFr
    AND 更新日付 <  @vcrKikanTo

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO