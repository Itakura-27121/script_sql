SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER [dbo].[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
GO


CREATE  TRIGGER [dbo].[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
ON 	[dbo].[M_FDBﾒｰｶｰ登録商品_IN]
FOR INSERT,UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名      :	[TR_FDBﾒｰｶｰ登録商品_IN_初回公開日付]
■	機能概要	:	[M_FDBﾒｰｶｰ登録商品_IN]の登録・更新時に条件を満たした場合に[初回公開日付]を更新する
■	備考        :
■	更新履歴	: 	Rev 24.7.30  V2A9-98 食の安心情報サービス リニューアル（s-1162） by 村山
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
UPDATE [dbo].[M_FDBﾒｰｶｰ登録商品_IN] 
SET
    [初回公開日付] = FORMAT(getdate(), 'yyyy/MM/dd HH:mm:ss') 
WHERE
    EXISTS ( 
        SELECT 'X'
        FROM INSERTED 
        LEFT JOIN DELETED 
        ON INSERTED.[ASPITﾒｰｶｰCD] = DELETED.[ASPITﾒｰｶｰCD] 
        AND INSERTED.[メーカーコード] = DELETED.[メーカーコード] 
        AND INSERTED.[メーカープライベートコード] = DELETED.[メーカープライベートコード] 
        AND INSERTED.[共通商品コード] = DELETED.[共通商品コード] 
        AND INSERTED.[指定業者CD] = DELETED.[指定業者CD] 
        -- 新規登録時に[非公開ﾌﾗｸﾞ] = 0 でレコードが登録された場合 or 更新時に[非公開ﾌﾗｸﾞ] = 1 から [非公開ﾌﾗｸﾞ] = 0 に変更された場合
        WHERE ((INSERTED.[非公開ﾌﾗｸﾞ] = 0 AND DELETED.[非公開ﾌﾗｸﾞ] IS NULL) OR (INSERTED.[非公開ﾌﾗｸﾞ] = 1 AND DELETED.[非公開ﾌﾗｸﾞ] = 0))
        AND [M_FDBﾒｰｶｰ登録商品_IN].[ASPITﾒｰｶｰCD] = INSERTED.[ASPITﾒｰｶｰCD] 
        AND [M_FDBﾒｰｶｰ登録商品_IN].[メーカーコード] = INSERTED.[メーカーコード] 
        AND [M_FDBﾒｰｶｰ登録商品_IN].[メーカープライベートコード] = INSERTED.[メーカープライベートコード] 
        AND [M_FDBﾒｰｶｰ登録商品_IN].[共通商品コード] = INSERTED.[共通商品コード] 
        AND [M_FDBﾒｰｶｰ登録商品_IN].[指定業者CD] = INSERTED.[指定業者CD]
    )

GO

