NoshuRotations = {}

function NoshuRotations:Init()
    self.Forms = Forms:New()
    self.Judgement = Judgement:New()
    self.MageRotations = MageRotations:New()

    print("NoshuRotations Loaded")
end

NoshuRotations:Init()