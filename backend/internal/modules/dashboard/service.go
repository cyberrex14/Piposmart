package dashboard

type Service struct {
	repository *Repository
}

func NewService(repository *Repository) *Service {
	return &Service{
		repository: repository,
	}
}

func (s *Service) GetSummary() (*DashboardSummary, error) {
	return s.repository.GetSummary()
}
